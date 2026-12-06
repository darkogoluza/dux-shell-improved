package wallrotate

import (
	"cmp"
	"math/rand/v2"
	"slices"
	"time"
)

type candidate struct {
	ID     string
	Weight int
}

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

func candidates(profiles map[string]ProfileConfig) []candidate {
	var out []candidate
	for id, p := range profiles {
		if p.Rotate {
			out = append(out, candidate{ID: id, Weight: max(p.Weight, 1)})
		}
	}
	slices.SortFunc(out, func(a, b candidate) int { return cmp.Compare(a.ID, b.ID) })
	return out
}

func remaining(cands []candidate, shown []string) (map[string]int, int) {
	left := map[string]int{}
	total := 0
	for _, c := range cands {
		n := max(c.Weight-countOf(shown, c.ID), 0)
		left[c.ID] = n
		total += n
	}
	return left, total
}

func countOf(list []string, id string) int {
	n := 0
	for _, s := range list {
		if s == id {
			n++
		}
	}
	return n
}

func pick(cands []candidate, shown []string, avoid string, rnd *rand.Rand) (string, []string) {
	known := map[string]bool{}
	for _, c := range cands {
		known[c.ID] = true
	}
	kept := slices.DeleteFunc(slices.Clone(shown), func(id string) bool { return !known[id] })
	left, total := remaining(cands, kept)
	if total == 0 {
		kept = nil
		left, total = remaining(cands, kept)
	}
	if total-left[avoid] > 0 {
		total -= left[avoid]
		left[avoid] = 0
	}
	n := rnd.IntN(total)
	for _, c := range cands {
		if n < left[c.ID] {
			return c.ID, append(kept, c.ID)
		}
		n -= left[c.ID]
	}
	return "", kept
}

func rotate(b bag, cands []candidate, now time.Time, hours int, active string, force bool, rnd *rand.Rand) (bag, bool) {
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
