package wallrotate

import (
	"encoding/json"
	"fmt"

	"github.com/duxlabs-dev/dux-go/ipc"
	"github.com/duxlabs-dev/dux-go/ipc/params"
	"github.com/duxlabs-dev/dux-shell/core/internal/server/models"
)

func HandleRequest(conn *ipc.ConnWriter, req ipc.Request, manager *Manager) {
	switch req.Method {
	case "wallrotate.getState":
		conn.Respond(req.ID, manager.GetState())
	case "wallrotate.setConfig":
		handleSetConfig(conn, req, manager)
	case "wallrotate.next":
		manager.Next()
		conn.Respond(req.ID, models.SuccessResult{Success: true, Message: "picking the next profile"})
	case "wallrotate.fadeDone":
		manager.FadeDone(uint64(params.FloatOpt(req.Params, "seq", 0)), params.BoolOpt(req.Params, "ok", false))
		conn.Respond(req.ID, models.SuccessResult{Success: true})
	case "wallrotate.subscribe":
		models.StreamSubscription(conn, req, manager, fmt.Sprintf("client-%p", conn), false)
	default:
		conn.RespondError(req.ID, fmt.Sprintf("unknown method: %s", req.Method))
	}
}

func handleSetConfig(conn *ipc.ConnWriter, req ipc.Request, manager *Manager) {
	raw, ok := params.Any(req.Params, "config")
	if !ok {
		conn.RespondError(req.ID, "missing or invalid 'config' parameter")
		return
	}
	data, err := json.Marshal(raw)
	var cfg Config
	if err == nil {
		err = json.Unmarshal(data, &cfg)
	}
	if err != nil {
		conn.RespondError(req.ID, err.Error())
		return
	}
	manager.SetConfig(cfg)
	conn.Respond(req.ID, models.SuccessResult{Success: true, Message: "wallrotate config set"})
}
