#!/usr/bin/env python3
import fcntl, json, signal, subprocess, sys

signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
signal.signal(signal.SIGINT, lambda *_: sys.exit(0))

lock = open("/tmp/polybar-i3ws.lock", "w")
try:
    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
except BlockingIOError:
    sys.exit(0)

icons=["󰖟","󰆍","󰨞","󰉋","󰎆","󰗃","󰈙","󰍡","󰊗","󰒓"]

def draw():
    raw = subprocess.check_output(["i3-msg", "-t", "get_workspaces"], text=True)
    ws = {x["num"]: x for x in json.loads(raw)}
    out = []
    for i, ic in enumerate(icons, 1):
        w = ws.get(i)
        if w and w.get("urgent"):
            seg = f"%{{B#cc6666}}%{{F#111111}} {ic} %{{F-}}%{{B#cc111111}}"
        elif w and w.get("focused"):
            seg = f"%{{B#cc222222}}%{{F#ffffff}}%{{+u}}%{{u#a3c8e8}} {ic} %{{-u}}%{{F-}}%{{B#cc111111}}"
        elif w:
            seg = f"%{{B#cc111111}}%{{F#cccccc}} {ic} %{{F-}}"
        else:
            seg = f"%{{B#cc111111}}%{{F#555555}} {ic} %{{F-}}"
        out.append(f"%{{A1:i3-msg workspace number {i}:}}{seg}%{{A}}")
    print("".join(out), flush=True)

try:
    draw()
    p = subprocess.Popen(
        ["i3-msg", "-t", "subscribe", "-m", '["workspace"]'],
        stdout=subprocess.PIPE,
    )
    for _ in p.stdout:
        draw()
except (BrokenPipeError, KeyboardInterrupt):
    sys.exit(0)
