package wallrotate

import (
	"os"
	"path/filepath"
	"testing"
)

func ptr[T any](v T) *T { return &v }

func TestChoiceForTime(t *testing.T) {
	e := Entry{Name: "Lake", Variants: []Variant{
		{From: "18:30", File: "sunset.jpg"},
		{From: "06:00", File: "sunrise.jpg"},
		{From: "21:00", File: "night.jpg"},
		{From: "10:00", File: "day.jpg"},
	}}
	cases := []struct {
		at   string
		want string
	}{
		{"00:00", "night.jpg"},
		{"05:59", "night.jpg"},
		{"06:00", "sunrise.jpg"},
		{"12:00", "day.jpg"},
		{"18:30", "sunset.jpg"},
		{"23:59", "night.jpg"},
	}
	for _, c := range cases {
		if got, _ := choiceForTime(e, minutes(c.at)); got != c.want {
			t.Errorf("at %s got %s, want %s", c.at, got, c.want)
		}
	}
	if got, _ := choiceForTime(Entry{File: "one.png"}, 600); got != "one.png" {
		t.Errorf("single file entry got %s", got)
	}
}

func TestSettingsLayering(t *testing.T) {
	f := File{Overrides: Overrides{Transition: ptr("wipe"), TransitionDuration: ptr(2.0)}}
	e := Entry{Name: "City", Overrides: Overrides{Transition: ptr("grow"), NaturalBlend: ptr(false)}, Variants: []Variant{
		{From: "07:00", File: "day.png", Overrides: Overrides{TransitionFPS: ptr(30.0)}},
		{From: "19:00", File: "night.png", Overrides: Overrides{Transition: ptr("fade")}},
	}}
	_, day := choiceForTime(e, minutes("12:00"))
	s := f.Settings(day...)
	if s.Transition != "grow" || s.Duration != 2 || s.FPS != 30 || s.NaturalBlend || s.ImageMode != "fill" {
		t.Errorf("day settings = %+v", s)
	}
	_, night := choiceForTime(e, minutes("20:00"))
	if s := f.Settings(night...); s.Transition != "fade" || s.FPS != 60 {
		t.Errorf("night settings = %+v", s)
	}
}

func TestCompleteAndResolve(t *testing.T) {
	dir := t.TempDir()
	if err := os.WriteFile(filepath.Join(dir, "a.jpg"), nil, 0o644); err != nil {
		t.Fatal(err)
	}
	f := File{Dir: dir}
	if got := f.Resolve("a.jpg"); got != filepath.Join(dir, "a.jpg") {
		t.Errorf("Resolve = %s", got)
	}
	if !f.Complete(Entry{File: "a.jpg"}) {
		t.Error("existing file reported incomplete")
	}
	if f.Complete(Entry{Name: "g", Variants: []Variant{{From: "07:00", File: "a.jpg"}, {From: "19:00", File: "gone.jpg"}}}) {
		t.Error("group with a missing variant reported complete")
	}
}

func TestParseAwwwQuery(t *testing.T) {
	size, shown := parseAwwwQuery(": DP-1: 2560x1440, scale: 1, currently displaying: image: /home/u/Pictures/lake day.jpg\n: HDMI-A-1: 1920x1080, scale: 1, currently displaying: color: 000000\n")
	if size != "2560x1440" || shown != "/home/u/Pictures/lake day.jpg" {
		t.Errorf("got %q %q", size, shown)
	}
	if size, shown := parseAwwwQuery(""); size != "" || shown != "" {
		t.Errorf("empty query got %q %q", size, shown)
	}
}
