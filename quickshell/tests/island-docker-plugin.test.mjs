import assert from "node:assert/strict";
import test from "node:test";
import { loadScript } from "./qml-script.mjs";

const docker = loadScript(new URL("../../plugins/islandDocker/Docker.js", import.meta.url));
const row = (Names, State, Status) => JSON.stringify({ Names, Image: "alpine", State, Status });

test("problems come first, clean exits are hidden, bad lines are skipped", () => {
    const text = [
        row("web", "running", "Up 5 minutes"),
        row("db", "running", "Up 2 hours (unhealthy)"),
        row("job", "exited", "Exited (0) 3 minutes ago"),
        row("crash", "exited", "Exited (137) 1 minute ago"),
        row("loop", "restarting", "Restarting (1) 4 seconds ago"),
        "not json"
    ].join("\n");
    const parsed = JSON.parse(JSON.stringify(docker.parse(text).map(container => [container.name, container.level])));
    assert.deepEqual(parsed, [["crash", "error"], ["db", "error"], ["loop", "warning"], ["web", ""]]);
});

test("stats keep cpu and the used half of memory per container", () => {
    const stats = docker.parseStats(JSON.stringify({ Name: "web", CPUPerc: "1.5%", MemUsage: "20MiB / 1GiB" }));
    assert.deepEqual(JSON.parse(JSON.stringify(stats)), { web: { cpu: "1.5%", memory: "20MiB" } });
});

test("only crashes from the last ten minutes count as news", () => {
    const text = [
        row("old", "exited", "Exited (137) 47 minutes ago"),
        row("fresh", "exited", "Exited (3) 2 minutes ago"),
        row("now", "exited", "Exited (1) Less than a second ago"),
        row("sick", "running", "Up 2 hours (unhealthy)")
    ].join("\n");
    const recent = JSON.parse(JSON.stringify(docker.parse(text).filter(container => container.recent).map(container => container.name)));
    assert.deepEqual(recent.sort(), ["fresh", "now", "sick"]);
});

test("alert status drops the changing time", () => {
    assert.equal(docker.brief("Exited (1) 3 minutes ago"), "Exited (1)");
    assert.equal(docker.brief("Exited (137) About a minute ago"), "Exited (137)");
    assert.equal(docker.brief("Up 2 hours (unhealthy)"), "Up (unhealthy)");
    assert.equal(docker.brief("Restarting (1) Less than a second ago"), "Restarting (1)");
});
