package wallrotate

import "testing"

func TestGPUFadeHandshake(t *testing.T) {
	m := &Manager{stop: make(chan struct{}), faded: make(chan fadeResult, 4)}
	s := Settings{Duration: 0.01, ImageMode: "fill"}

	m.FadeDone(99, true)
	m.FadeDone(1, false)
	if m.gpuFade("/a.jpg", "/b.jpg", s) {
		t.Fatal("a failed gpu fade reported success")
	}
	if m.GetState().Fade != nil {
		t.Fatal("fade not cleared after failure")
	}

	m.FadeDone(2, true)
	if !m.gpuFade("/a.jpg", "/b.jpg", s) {
		t.Fatal("a finished gpu fade reported failure")
	}
}
