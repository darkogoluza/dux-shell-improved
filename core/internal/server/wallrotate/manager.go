package wallrotate

import (
	"encoding/json"
	"errors"
	"io/fs"
	"math/rand/v2"
	"os"
	"path/filepath"
	"reflect"
	"sync"
	"time"

	"github.com/duxlabs-dev/dux-shell/core/internal/log"
	"github.com/duxlabs-dev/dux-shell/core/internal/server/pubsub"
	"github.com/duxlabs-dev/dux-shell/core/internal/utils"
)

const (
	defaultHours = 24
	maxHours     = 24 * 7
)

type Manager struct {
	configMu  sync.RWMutex
	config    Config
	hasConfig bool

	stateMu sync.RWMutex
	state   State

	subscribers pubsub.Broker[State]

	trigger chan struct{}
	next    chan struct{}
	stop    chan struct{}
	wg      sync.WaitGroup

	bag     bag
	shown   string
	drawing bool
	seq     uint64
	rnd     *rand.Rand
}

func NewManager() *Manager {
	m := &Manager{
		trigger: make(chan struct{}, 1),
		next:    make(chan struct{}, 1),
		stop:    make(chan struct{}),
		bag:     loadBag(),
		rnd:     rand.New(rand.NewPCG(rand.Uint64(), rand.Uint64())),
	}
	m.wg.Add(1)
	go m.loop()
	return m
}

func statePath() string {
	return filepath.Join(utils.XDGStateHome(), "dms", "wallrotate.json")
}

func loadBag() bag {
	var b bag
	data, err := os.ReadFile(statePath())
	if err == nil {
		_ = json.Unmarshal(data, &b)
	}
	return b
}

func saveBag(b bag) {
	path := statePath()
	data, err := json.Marshal(b)
	if err != nil {
		return
	}
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return
	}
	if err := os.WriteFile(path, data, 0o644); err != nil {
		log.Warnf("wallrotate: failed to save rotation state: %v", err)
	}
}

func (m *Manager) GetState() State {
	m.stateMu.RLock()
	defer m.stateMu.RUnlock()
	return m.state
}

func (m *Manager) Subscribe(id string) chan State {
	return m.subscribers.Subscribe(id)
}

func (m *Manager) Unsubscribe(id string, ch chan State) {
	m.subscribers.Unsubscribe(id, ch)
}

func (m *Manager) SetConfig(cfg Config) {
	m.configMu.Lock()
	if m.hasConfig && reflect.DeepEqual(m.config, cfg) {
		m.configMu.Unlock()
		return
	}
	m.config = cfg
	m.hasConfig = true
	m.configMu.Unlock()
	signal(m.trigger)
}

func (m *Manager) Next() {
	signal(m.next)
}

func (m *Manager) Close() {
	select {
	case <-m.stop:
		return
	default:
		close(m.stop)
	}
	m.wg.Wait()
	m.subscribers.Close()
}

func signal(ch chan struct{}) {
	select {
	case ch <- struct{}{}:
	default:
	}
}

func (m *Manager) getConfig() (Config, bool) {
	m.configMu.RLock()
	defer m.configMu.RUnlock()
	return m.config, m.hasConfig
}

func (m *Manager) loop() {
	defer m.wg.Done()
	timer := time.NewTimer(0)
	defer timer.Stop()
	for {
		force := false
		select {
		case <-m.stop:
			return
		case <-m.trigger:
		case <-m.next:
			force = true
		case <-timer.C:
		}
		wait := 24 * time.Hour
		if m.step(time.Now(), force) {
			now := time.Now()
			wait = now.Truncate(time.Minute).Add(time.Minute).Sub(now)
		}
		timer.Reset(wait)
	}
}

func (m *Manager) step(now time.Time, force bool) bool {
	file, err := loadFile(configPath())
	st := State{Wallpapers: file.Keys()}
	if err != nil && !errors.Is(err, fs.ErrNotExist) {
		st.Error = err.Error()
	}
	cfg, ok := m.getConfig()
	if !ok {
		m.publish(st)
		return false
	}

	if cfg.Enabled {
		hours := cfg.IntervalHours
		if hours <= 0 {
			hours = defaultHours
		}
		hours = min(hours, maxHours)
		cands := candidates(cfg.Profiles)
		next, picked := rotate(m.bag, cands, now, hours, cfg.ActiveProfile, force, m.rnd)
		if !reflect.DeepEqual(next, m.bag) {
			m.bag = next
			saveBag(next)
		}
		if picked {
			m.seq++
			log.Infof("wallrotate: picked profile %s", next.Profile)
		}
		_, st.RoundTotal = remaining(cands, nil)
		st.RoundShown = len(m.bag.Shown)
		if len(cands) > 0 {
			st.NextRotation = slotStart(slotOf(now, hours)+1, hours, now.Location())
		}
	}
	st.Profile, st.PickSeq, st.PickProfile = cfg.ActiveProfile, m.seq, m.bag.Profile

	if st.Error != "" {
		prev := m.GetState()
		st.Drawing, st.Wallpaper, st.File = prev.Drawing, prev.Wallpaper, prev.File
	} else {
		m.draw(now, cfg.Profiles[cfg.ActiveProfile].Wallpaper, file, &st)
	}
	m.publish(st)
	return cfg.Enabled || m.drawing
}

func (m *Manager) draw(now time.Time, key string, file File, st *State) {
	entry, found := file.Find(key)
	if key != "" && (!found || !file.Complete(entry)) {
		st.Error = "wallpaper " + key + " is missing from config.json or its files are gone"
	}
	if key == "" || st.Error != "" {
		if m.drawing {
			hide()
			m.drawing, m.shown = false, ""
		}
		return
	}
	st.Missing = missingTools()
	name, layers := choiceForTime(entry, now.Hour()*60+now.Minute())
	path := file.Resolve(name)
	if path != m.shown {
		show(path, file.Settings(layers...))
		m.shown = path
	}
	m.drawing = true
	st.Drawing, st.Wallpaper, st.File = true, key, path
}

func (m *Manager) publish(st State) {
	m.stateMu.Lock()
	if reflect.DeepEqual(m.state, st) {
		m.stateMu.Unlock()
		return
	}
	m.state = st
	m.stateMu.Unlock()
	m.subscribers.Publish(st)
}
