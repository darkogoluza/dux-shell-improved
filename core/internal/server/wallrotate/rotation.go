package wallrotate

import (
	"math/rand/v2"
	"slices"
	"time"
)

type bag struct {
	Slot    int64    `json:"slot"`
	Hours   int      `json:"hours"`
	Profile string   `json:"profile"`
	Shown   []string `json:"shown"`
}

func wallHours(t time.Time) int64 {
	y, m, d := t.Date()
	days := time.Date(y, m, d, 0, 0, 0, 0, time.UTC).Unix() / 86400
	return days*24 + int64(t.Hour())
}

func slotOf(t time.Time, hours int) int64 {
	return wallHours(t) / int64(hours)
}

func slotStart(slot int64, hours int, loc *time.Location) time.Time {
	h := slot * int64(hours)
	return time.Date(1970, 1, 1+int(h/24), int(h%24), 0, 0, 0, loc)
}

func candidates(profiles map[string]ProfileConfig) []string {
	var out []string
	for id, p := range profiles {
		if p.Rotate {
			out = append(out, id)
		}
	}
	slices.Sort(out)
	return out
}

func pick(cands []string, shown []string, avoid string, rnd *rand.Rand) (string, []string) {
	kept := slices.DeleteFunc(slices.Clone(shown), func(id string) bool { return !slices.Contains(cands, id) })
	left := slices.DeleteFunc(slices.Clone(cands), func(id string) bool { return slices.Contains(kept, id) })
	if len(left) == 0 {
		kept = nil
		left = slices.Clone(cands)
	}
	if len(left) > 1 {
		left = slices.DeleteFunc(left, func(id string) bool { return id == avoid })
	}
	id := left[rnd.IntN(len(left))]
	return id, append(kept, id)
}

func rotate(b bag, cands []string, now time.Time, hours int, active string, force bool, rnd *rand.Rand) (bag, bool) {
	slot := slotOf(now, hours)
	if len(cands) == 0 {
		return b, false
	}
	if !force && b.Hours != 0 && (b.Hours != hours || b.Slot == slot) {
		b.Slot, b.Hours = slot, hours
		return b, false
	}
	id, shown := pick(cands, b.Shown, active, rnd)
	return bag{Slot: slot, Hours: hours, Profile: id, Shown: shown}, true
}
