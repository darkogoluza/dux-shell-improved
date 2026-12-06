package wallrotate

import (
	"cmp"
	"encoding/json"
	"os"
	"path/filepath"
	"slices"
	"strconv"
	"strings"

	"github.com/duxlabs-dev/dux-shell/core/internal/utils"
)

type Overrides struct {
	Transition         *string  `json:"transition"`
	TransitionDuration *float64 `json:"transition_duration"`
	TransitionFPS      *float64 `json:"transition_fps"`
	NaturalBlend       *bool    `json:"natural_blend"`
}

type Variant struct {
	From string `json:"from"`
	File string `json:"file"`
	Overrides
}

type Entry struct {
	Name     string    `json:"name"`
	File     string    `json:"file"`
	Variants []Variant `json:"variants"`
	Overrides
}

type File struct {
	Dir          string  `json:"dir"`
	ImageMode    string  `json:"image_mode"`
	VideoOptions string  `json:"video_options"`
	Wallpapers   []Entry `json:"wallpapers"`
	Overrides
}

type Settings struct {
	ImageMode    string
	VideoOptions string
	Transition   string
	Duration     float64
	FPS          int
	NaturalBlend bool
}

func configPath() string {
	return filepath.Join(utils.XDGConfigHome(), "wallrotate", "config.json")
}

func loadFile(path string) (File, error) {
	var f File
	data, err := os.ReadFile(path)
	if err != nil {
		return f, err
	}
	err = json.Unmarshal(data, &f)
	return f, err
}

func (e Entry) Key() string {
	if e.Name != "" {
		return e.Name
	}
	return e.File
}

func (f File) Keys() []string {
	keys := make([]string, 0, len(f.Wallpapers))
	for _, e := range f.Wallpapers {
		keys = append(keys, e.Key())
	}
	return keys
}

func (f File) Find(key string) (Entry, bool) {
	for _, e := range f.Wallpapers {
		if e.Key() == key {
			return e, true
		}
	}
	return Entry{}, false
}

func (f File) Resolve(path string) string {
	path = expand(path)
	if filepath.IsAbs(path) {
		return path
	}
	base := f.Dir
	if base == "" {
		base = "~"
	}
	return filepath.Join(expand(base), path)
}

func (f File) Complete(e Entry) bool {
	files := []string{e.File}
	if len(e.Variants) > 0 {
		files = files[:0]
		for _, v := range e.Variants {
			files = append(files, v.File)
		}
	}
	for _, file := range files {
		if file == "" {
			return false
		}
		if _, err := os.Stat(f.Resolve(file)); err != nil {
			return false
		}
	}
	return true
}

func expand(path string) string {
	if path == "~" || strings.HasPrefix(path, "~/") {
		home, _ := os.UserHomeDir()
		return filepath.Join(home, path[1:])
	}
	return path
}

func minutes(hhmm string) int {
	h, m, ok := strings.Cut(hhmm, ":")
	hour, err1 := strconv.Atoi(strings.TrimSpace(h))
	minute, err2 := strconv.Atoi(strings.TrimSpace(m))
	if !ok || err1 != nil || err2 != nil {
		return 0
	}
	return hour*60 + minute
}

func choiceForTime(e Entry, nowMin int) (string, []Overrides) {
	if len(e.Variants) == 0 {
		return e.File, []Overrides{e.Overrides}
	}
	vs := slices.Clone(e.Variants)
	slices.SortStableFunc(vs, func(a, b Variant) int { return minutes(a.From) - minutes(b.From) })
	current := vs[len(vs)-1]
	for _, v := range vs {
		if minutes(v.From) <= nowMin {
			current = v
		}
	}
	return current.File, []Overrides{e.Overrides, current.Overrides}
}

func (f File) Settings(layers ...Overrides) Settings {
	s := Settings{
		ImageMode:    cmp.Or(f.ImageMode, "fill"),
		VideoOptions: cmp.Or(f.VideoOptions, "no-audio loop"),
		Transition:   "fade",
		Duration:     1,
		FPS:          60,
		NaturalBlend: true,
	}
	for _, o := range append([]Overrides{f.Overrides}, layers...) {
		if o.Transition != nil {
			s.Transition = *o.Transition
		}
		if o.TransitionDuration != nil {
			s.Duration = *o.TransitionDuration
		}
		if o.TransitionFPS != nil && *o.TransitionFPS >= 1 {
			s.FPS = int(*o.TransitionFPS)
		}
		if o.NaturalBlend != nil {
			s.NaturalBlend = *o.NaturalBlend
		}
	}
	return s
}
