#!/usr/bin/env python3
import fcntl, json, signal, subprocess, sys

signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
signal.signal(signal.SIGINT, lambda *_: sys.exit(0))

lock = open("/tmp/polybar-i3ws.lock", "w")
try:
    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
except BlockingIOError:
    sys.exit(0)

icons = ["󰖟","󰆍","󰨞","󰉋","󰎆","󰗃","󰈙","󰍡","󰊗","󰒓"]
current_mode = "default"
scratch_count = 0

def get_scratchpad_count():
    try:
        tree = json.loads(subprocess.check_output(["i3-msg", "-t", "get_tree"], text=True))
        for out in tree.get("nodes", []):
            if out.get("name") == "__i3":
                for con in out.get("nodes", []):
                    if con.get("name") == "__i3_scratch":
                        return len(con.get("floating_nodes", []))
    except Exception:
        pass
    return 0

def draw():
    raw = subprocess.check_output(["i3-msg", "-t", "get_workspaces"], text=True)
    ws = {x["num"]: x for x in json.loads(raw)}
    out = []
    for i, ic in enumerate(icons, 1):
        w = ws.get(i)
        if w and w.get("urgent"):
            seg = f"%{{B#cc6666}}%{{F#ffffff}}%{{O4}}{ic}%{{O4}}%{{F-}}%{{B-}}"
        elif w and w.get("focused"):
            seg = f"%{{+u}}%{{u#ffffff}}%{{F#ffffff}}%{{O4}}{ic}%{{O4}}%{{F-}}%{{-u}}"
        elif w:
            seg = f"%{{F#dce0e6}}%{{O4}}{ic}%{{O4}}%{{F-}}"
        else:
            seg = f"%{{F#9aa0a8}}%{{O4}}{ic}%{{O4}}%{{F-}}"
        out.append(f"%{{A1:i3-msg workspace number {i}:}}{seg}%{{A}}")
    if current_mode != "default":
        out.append(f" %{{B#f2cc78}}%{{F#111111}}%{{O4}}[{current_mode}]%{{O4}}%{{F-}}%{{B-}}")
    if scratch_count > 0:
        out.append(f" %{{A1:i3-msg scratchpad show:}}%{{F#ffffff}}󰖲 {scratch_count}%{{F-}}%{{A}}")
    print("".join(out), flush=True)

try:
    scratch_count = get_scratchpad_count()
    draw()
    p = subprocess.Popen(
        ["i3-msg", "-t", "subscribe", "-m", '["workspace", "mode", "window"]'],
        stdout=subprocess.PIPE,
        text=True,
    )
    for line in p.stdout:
        try:
            ev = json.loads(line)
        except json.JSONDecodeError:
            continue
        change = ev.get("change", "")
        if "container" in ev:
            if change in ("move", "close"):
                new_cnt = get_scratchpad_count()
                if new_cnt != scratch_count:
                    scratch_count = new_cnt
                    draw()
            continue
        if change and "current" not in ev:
            current_mode = change
        draw()
except (BrokenPipeError, KeyboardInterrupt):
    sys.exit(0)
