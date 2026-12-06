package wallrotate

import (
	"fmt"
	"math"
	"os"
	"os/exec"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
	"syscall"
	"time"

	"github.com/duxlabs-dev/dux-shell/core/internal/log"
	"github.com/duxlabs-dev/dux-shell/core/internal/lowprio"
	"github.com/duxlabs-dev/dux-shell/core/internal/utils"
)

const playerStartup = 1500 * time.Millisecond

var (
	videoExts = []string{".mp4", ".mkv", ".webm", ".mov", ".avi", ".m4v"}
	tools     = []string{"awww", "awww-daemon", "mpvpaper", "ffmpeg"}
)

func isVideo(path string) bool {
	return slices.Contains(videoExts, strings.ToLower(filepath.Ext(path)))
}

func missingTools() []string {
	var out []string
	for _, t := range tools {
		if !utils.CommandExists(t) {
			out = append(out, t)
		}
	}
	return out
}

func run(name string, args ...string) error {
	return exec.Command(name, args...).Run()
}

func output(name string, args ...string) string {
	out, _ := exec.Command(name, args...).Output()
	return string(out)
}

func detach(name string, args ...string) {
	cmd := exec.Command(name, args...)
	cmd.SysProcAttr = &syscall.SysProcAttr{Setsid: true}
	if err := cmd.Start(); err != nil {
		log.Warnf("wallrotate: %s: %v", name, err)
		return
	}
	go func() { _ = cmd.Wait() }()
}

func videoPlaying(path string) bool {
	return strings.Contains(output("pgrep", "-af", "mpvpaper"), path)
}

func parseAwwwQuery(out string) (size, shown string) {
	line, _, _ := strings.Cut(out, "\n")
	if line == "" {
		return "", ""
	}
	head, _, _ := strings.Cut(line, ",")
	for _, part := range strings.Split(head, ":") {
		if p := strings.TrimSpace(part); strings.Contains(p, "x") {
			size = p
			break
		}
	}
	if _, after, ok := strings.Cut(line, "image: "); ok {
		shown = strings.TrimSpace(after)
	}
	return size, shown
}

func awwwImg(path string, s Settings, kind string, duration float64) {
	resize := "fit"
	if s.ImageMode == "fill" {
		resize = "crop"
	}
	_ = run("awww", "img", path,
		"--resize", resize,
		"--transition-type", kind,
		"--transition-duration", strconv.FormatFloat(duration, 'f', -1, 64),
		"--transition-fps", strconv.Itoa(s.FPS))
}

func lastFrameTime(duration float64, fps int) float64 {
	frames := math.Round(duration * float64(fps))
	return math.Round((frames-1)/float64(fps)*1e6) / 1e6
}

func fadeArgs(src, dst, size string, duration float64, fps int, out string) []string {
	w, h, _ := strings.Cut(size, "x")
	fit := fmt.Sprintf("scale=%s:%s:force_original_aspect_ratio=increase:flags=lanczos,crop=%s:%s,format=gbrpf32le,zscale=tin=iec61966-2-1:t=linear", w, h, w, h)
	blend := fmt.Sprintf("blend=all_expr='A+(B-A)*clip(T/%s\\,0\\,1)'", strconv.FormatFloat(lastFrameTime(duration, fps), 'f', -1, 64))
	d := strconv.FormatFloat(duration, 'f', -1, 64)
	r := strconv.Itoa(fps)
	return []string{"-hide_banner", "-loglevel", "error", "-y",
		"-loop", "1", "-framerate", r, "-t", d, "-i", src,
		"-loop", "1", "-framerate", r, "-t", d, "-i", dst,
		"-filter_complex", fmt.Sprintf("[0]%s[a];[1]%s[b];[a][b]%s,zscale=tin=linear:t=iec61966-2-1,format=gbrp[v]", fit, fit, blend),
		"-map", "[v]", "-frames:v", strconv.Itoa(int(math.Round(duration * float64(fps)))),
		"-c:v", "libx264rgb", "-preset", "ultrafast", "-crf", "8", out}
}

func naturalFade(src, dst, size string, s Settings) {
	tmp, err := os.MkdirTemp(os.Getenv("XDG_RUNTIME_DIR"), "wallrotate-")
	if err != nil {
		awwwImg(dst, s, "fade", s.Duration)
		return
	}
	defer func() {
		_ = run("pkill", "-x", "mpvpaper")
		_ = os.RemoveAll(tmp)
	}()

	video := filepath.Join(tmp, "fade.mkv")
	lowprio.Run(func() { err = run("ffmpeg", fadeArgs(src, dst, size, s.Duration, s.FPS, video)...) })
	if err != nil {
		log.Warnf("wallrotate: natural fade failed (%v), plain fade instead", err)
		awwwImg(dst, s, "fade", s.Duration)
		return
	}
	_ = run("pkill", "-x", "mpvpaper")
	detach("mpvpaper", "-o", "no-audio --loop-file=no --keep-open=yes --hwdec=no", "*", video)
	time.Sleep(playerStartup + time.Duration(s.Duration*float64(time.Second)))
	awwwImg(dst, s, "none", 0)
	time.Sleep(400 * time.Millisecond)
}

func show(path string, s Settings, gpuFade func(src, dst string, s Settings) bool) {
	if isVideo(path) {
		if !videoPlaying(path) {
			_ = run("pkill", "-x", "mpvpaper")
			detach("mpvpaper", "-o", s.VideoOptions, "*", path)
			time.Sleep(time.Second)
		}
		_ = run("awww", "kill")
		return
	}
	if run("pgrep", "-x", "awww-daemon") != nil {
		detach("awww-daemon")
		time.Sleep(time.Second)
	}
	size, current := parseAwwwQuery(output("awww", "query"))
	if current != path {
		_, statErr := os.Stat(current)
		if s.Transition == "fade" && s.NaturalBlend && size != "" && current != "" && statErr == nil {
			if gpuFade == nil || !gpuFade(current, path, s) {
				naturalFade(current, path, size, s)
			}
		} else {
			awwwImg(path, s, s.Transition, s.Duration)
			time.Sleep(300 * time.Millisecond)
		}
	}
	_ = run("pkill", "-x", "mpvpaper")
}

func hide() {
	_ = run("pkill", "-x", "mpvpaper")
	_ = run("awww", "kill")
}
