package wallrotate

import (
	"math/rand/v2"
	"slices"
	"testing"
	"time"
)

func seeded(seed uint64) *rand.Rand {
	return rand.New(rand.NewPCG(seed, seed))
}

func TestPickShuffleBag(t *testing.T) {
	cands := []candidate{{"a", 1}, {"b", 1}, {"c", 1}}
	for seed := range uint64(50) {
		rnd := seeded(seed)
		var shown []string
		var id string
		var round []string
		for range 3 {
			id, shown = pick(cands, shown, id, rnd)
			round = append(round, id)
		}
		slices.Sort(round)
		if !slices.Equal(round, []string{"a", "b", "c"}) {
			t.Fatalf("seed %d: round = %v, want each profile once", seed, round)
		}
		last := id
		id, shown = pick(cands, shown, last, rnd)
		if id == last || len(shown) != 1 {
			t.Fatalf("seed %d: new round picked %q after %q, shown %v", seed, id, last, shown)
		}
	}
}

func TestPickWeight(t *testing.T) {
	cands := []candidate{{"a", 3}, {"b", 1}}
	rnd := seeded(1)
	counts := map[string]int{}
	var shown []string
	var id string
	for range 4 * 25 {
		id, shown = pick(cands, shown, id, rnd)
		counts[id]++
	}
	if counts["a"] != 75 || counts["b"] != 25 {
		t.Fatalf("counts = %v, want a 75 and b 25", counts)
	}
}

func TestPickAvoidsActiveWhenPossible(t *testing.T) {
	cands := []candidate{{"a", 2}, {"b", 1}}
	for seed := range uint64(20) {
		if id, _ := pick(cands, nil, "a", seeded(seed)); id != "b" {
			t.Fatalf("seed %d: picked %q while b was available", seed, id)
		}
		if id, _ := pick(cands, []string{"b"}, "a", seeded(seed)); id != "a" {
			t.Fatalf("seed %d: picked %q, only a has tickets left", seed, id)
		}
	}
	if id, _ := pick([]candidate{{"a", 1}}, []string{"a"}, "a", seeded(1)); id != "a" {
		t.Fatalf("single profile picked %q", id)
	}
}

func TestPickForgetsRemovedProfiles(t *testing.T) {
	cands := []candidate{{"a", 1}, {"b", 1}}
	_, shown := pick(cands, []string{"gone", "a"}, "", seeded(1))
	if !slices.Equal(shown, []string{"a", "b"}) {
		t.Fatalf("shown = %v, want [a b]", shown)
	}
}

func TestRotateInterval(t *testing.T) {
	loc := time.FixedZone("test", 2*3600)
	at := func(day, hour, minute int) time.Time { return time.Date(2026, 12, day, hour, minute, 0, 0, loc) }
	cands := []candidate{{"a", 1}, {"b", 1}, {"c", 1}}
	rnd := seeded(7)

	b, picked := rotate(bag{}, cands, at(6, 15, 0), 24, "", false, rnd)
	if !picked {
		t.Fatal("first run did not pick")
	}
	cases := []struct {
		name  string
		now   time.Time
		hours int
		force bool
		want  bool
	}{
		{"same day", at(6, 23, 59), 24, false, false},
		{"midnight", at(7, 0, 0), 24, false, true},
		{"later that day", at(7, 18, 0), 24, false, false},
		{"days powered off", at(10, 9, 0), 24, false, true},
		{"next", at(10, 9, 1), 24, true, true},
		{"interval changed", at(10, 9, 2), 6, false, false},
		{"same six hours", at(10, 11, 59), 6, false, false},
		{"six hour boundary", at(10, 12, 0), 6, false, true},
	}
	for _, c := range cases {
		before := len(b.Shown)
		b, picked = rotate(b, cands, c.now, c.hours, b.Profile, c.force, rnd)
		if picked != c.want {
			t.Fatalf("%s: picked = %v, want %v", c.name, picked, c.want)
		}
		if picked && len(b.Shown) != before%3+1 {
			t.Fatalf("%s: shown %v after %d", c.name, b.Shown, before)
		}
	}
	if _, picked := rotate(b, nil, at(20, 0, 0), 24, "", true, rnd); picked {
		t.Fatal("picked with no profiles")
	}
}

func TestSlotStart(t *testing.T) {
	loc := time.FixedZone("test", -5*3600)
	cases := []struct {
		now   time.Time
		hours int
		want  time.Time
	}{
		{time.Date(2026, 12, 6, 15, 30, 0, 0, loc), 24, time.Date(2026, 12, 7, 0, 0, 0, 0, loc)},
		{time.Date(2026, 12, 6, 15, 30, 0, 0, loc), 6, time.Date(2026, 12, 6, 18, 0, 0, 0, loc)},
		{time.Date(2026, 12, 6, 23, 0, 0, 0, loc), 1, time.Date(2026, 12, 7, 0, 0, 0, 0, loc)},
	}
	for _, c := range cases {
		got := slotStart(slotOf(c.now, c.hours)+1, c.hours, loc)
		if !got.Equal(c.want) {
			t.Errorf("next after %v every %dh = %v, want %v", c.now, c.hours, got, c.want)
		}
	}
	twoDays := slotStart(slotOf(time.Date(2026, 12, 6, 10, 0, 0, 0, loc), 48)+1, 48, loc)
	if twoDays.Hour() != 0 || twoDays.Sub(time.Date(2026, 12, 6, 0, 0, 0, 0, loc)) > 48*time.Hour {
		t.Errorf("two day rotation next = %v, want a midnight within two days", twoDays)
	}
}
