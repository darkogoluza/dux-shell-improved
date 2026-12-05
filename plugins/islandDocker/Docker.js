.pragma library

function lines(text) {
    return String(text || "").split("\n").map(line => line.trim()).filter(Boolean).map(line => {
        try {
            return JSON.parse(line);
        } catch (error) {
            return null;
        }
    }).filter(Boolean);
}

// "error" for crashed or unhealthy, "warning" for restarting, "" otherwise.
function level(state, status) {
    if (/\(unhealthy\)/.test(status))
        return "error";
    if (state === "restarting")
        return "warning";
    if (state === "exited" && !/^Exited \(0\)/.test(status))
        return "error";
    return "";
}

// recent exits and ongoing problems
function recent(state, status) {
    if (state !== "exited")
        return true;
    const match = /^Exited \(\d+\) (Less than a second|\d+ seconds|About a minute|(\d+) minutes) ago/.exec(status);
    return !!match && (!match[2] || Number(match[2]) <= 10);
}

function brief(status) {
    return String(status || "").replace(/ (Less than a second|About an? \w+|\d+ \w+)( ago)?/, "");
}

function parse(text) {
    return lines(text).map(row => ({
        name: row.Names || "",
        image: row.Image || "",
        state: row.State || "",
        status: row.Status || "",
        level: level(row.State || "", row.Status || ""),
        recent: recent(row.State || "", row.Status || "")
    })).filter(container => container.name && (container.state !== "exited" || container.level !== ""))
        .sort((a, b) => (b.level === "error") - (a.level === "error") || (b.level !== "") - (a.level !== "") || a.name.localeCompare(b.name));
}

function parseStats(text) {
    const result = {};
    for (const row of lines(text)) {
        if (row.Name)
            result[row.Name] = {cpu: row.CPUPerc || "", memory: (row.MemUsage || "").split(" / ")[0]};
    }
    return result;
}
