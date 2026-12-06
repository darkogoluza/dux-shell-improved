package wallrotate

import "time"

type ProfileConfig struct {
	Wallpaper string `json:"wallpaper"`
	Rotate    bool   `json:"rotate"`
}

type Config struct {
	Enabled       bool                     `json:"enabled"`
	IntervalHours int                      `json:"intervalHours"`
	ActiveProfile string                   `json:"activeProfile"`
	Profiles      map[string]ProfileConfig `json:"profiles"`
	GPUFade       bool                     `json:"gpuFade"`
}

type Fade struct {
	Seq        uint64 `json:"seq"`
	From       string `json:"from"`
	To         string `json:"to"`
	DurationMs int    `json:"durationMs"`
	Fit        bool   `json:"fit"`
}

type State struct {
	Profile      string    `json:"profile"`
	Drawing      bool      `json:"drawing"`
	Wallpaper    string    `json:"wallpaper"`
	File         string    `json:"file"`
	Wallpapers   []string  `json:"wallpapers"`
	Error        string    `json:"error"`
	Missing      []string  `json:"missing"`
	PickSeq      uint64    `json:"pickSeq"`
	PickProfile  string    `json:"pickProfile"`
	NextRotation time.Time `json:"nextRotation,omitzero"`
	RoundShown   int       `json:"roundShown"`
	RoundTotal   int       `json:"roundTotal"`
	Fade         *Fade     `json:"fade,omitempty"`
}
