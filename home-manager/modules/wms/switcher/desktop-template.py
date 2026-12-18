"""desktop-template: switch the desktop between the templates in wms/templates.

A template is a wallpaper (live video + its first frame), the lock screen and login screen image,
the video plugin's settings and a desktop clock layout. Each choice (template, wallpaper mode,
clock) is either set in home.nix (custom.desktop.*) or null; null choices are made here (or in the
switcher popup, which runs this command) and remembered across logins.

  desktop-template list                 templates from your Nix config
  desktop-template status [--json]      what is in use, and what Nix sets
  desktop-template apply [--template ID] [--wallpaper-mode power|live|static] [--clock rainmeter|conky|none]
  desktop-template daemon               login: apply everything, then follow the power profile

Files:
  ~/.local/share/desktop-template/templates.json   written by Home Manager (wms/desktop.nix)
  ~/.local/state/desktop-template/choice.json      your choices for the null settings
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

HOME = Path.home()
MANIFEST = Path(os.environ.get("DESKTOP_TEMPLATE_MANIFEST",
                               HOME / ".local/share/desktop-template/templates.json"))
STATE_DIR = Path(os.environ.get("XDG_STATE_HOME", HOME / ".local/state")) / "desktop-template"
CHOICE = STATE_DIR / "choice.json"
CONKY_LAYOUT = STATE_DIR / "clock-layout.lua"
KEYS = ("template", "wallpaperMode", "clock")
MODES = ("power", "live", "static")
CLOCKS = ("rainmeter", "conky", "none")


def log(*a) -> None:
    print("desktop-template:", *a, flush=True)


# ---------------------------------------------------------------------------------------- settings

def manifest() -> dict:
    return json.loads(MANIFEST.read_text())


def choices() -> dict:
    try:
        return json.loads(CHOICE.read_text())
    except (OSError, ValueError):
        return {}


def save_choices(c: dict) -> None:
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    tmp = CHOICE.with_suffix(".tmp")
    tmp.write_text(json.dumps(c, indent=1))
    tmp.replace(CHOICE)


def valid(m: dict, key: str, value) -> bool:
    if key == "template":
        return value in m["templates"]
    if key == "wallpaperMode":
        return value in MODES
    return value in m.get("clocks", CLOCKS)


def effective(m: dict) -> dict:
    """Nix value if set, else your last choice, else the fallback."""
    c = choices()
    out = {}
    for k in KEYS:
        d = m["declared"].get(k)
        if d is not None:
            out[k] = d
        elif valid(m, k, c.get(k)):
            out[k] = c[k]
        else:
            out[k] = m["fallback"][k]
    return out


# ---------------------------------------------------------------------------------------- plasma

def plasma_script(js: str) -> str:
    """Run a Plasma desktop script (the same API plasma-manager uses)."""
    r = subprocess.run(["busctl", "--user", "call", "org.kde.plasmashell", "/PlasmaShell",
                        "org.kde.PlasmaShell", "evaluateScript", "s", js],
                       capture_output=True, text=True, timeout=30)
    if r.returncode != 0:
        raise RuntimeError(r.stderr.strip() or "plasmashell script failed")
    out = r.stdout.strip()
    if out.startswith('s "') and out.endswith('"'):
        out = json.loads(out[2:])
    return out


def wait_for_plasmashell(seconds: int = 60) -> bool:
    for _ in range(seconds):
        if subprocess.run(["busctl", "--user", "status", "org.kde.plasmashell"],
                          capture_output=True).returncode == 0:
            return True
        time.sleep(1)
    return False


def power_profile() -> str:
    r = subprocess.run(["busctl", "--system", "get-property", "net.hadess.PowerProfiles",
                        "/net/hadess/PowerProfiles", "net.hadess.PowerProfiles", "ActiveProfile"],
                       capture_output=True, text=True)
    out = r.stdout.strip()
    return json.loads(out[2:]) if out.startswith('s "') else ""


# ---------------------------------------------------------------------------------------- parts

def wallpaper_kind(mode: str) -> str:
    """live or static, for a wallpaper mode (power: video only on the performance profile)."""
    if mode == "power":
        return "live" if power_profile() == "performance" else "static"
    return mode


def apply_wallpaper(m: dict, t: dict, mode: str) -> str:
    kind = wallpaper_kind(mode)
    if kind == "live":
        plugin = m["videoPlugin"]
        cfg = dict(t["videoPlugin"])
        cfg["VideoUrls"] = json.dumps([{
            "filename": "file://" + t["video"], "enabled": True, "duration": 0, "customDuration": 0,
            "playbackRate": 0, "alternativePlaybackRate": 0, "loop": False, "dayNightPhase": 4}])
    else:
        plugin = "org.kde.image"
        cfg = {"Image": "file://" + t["still"]}
    plasma_script(f"""
        var cfg = {json.dumps(cfg)};
        desktops().forEach(function (d) {{
            d.wallpaperPlugin = {json.dumps(plugin)};
            d.currentConfigGroup = ["Wallpaper", {json.dumps(plugin)}, "General"];
            for (var k in cfg) d.writeConfig(k, cfg[k]);
        }});""")
    return kind


def apply_lockscreen(t: dict) -> None:
    base = ["kwriteconfig6", "--file", "kscreenlockerrc", "--group", "Greeter"]
    subprocess.run(base + ["--key", "WallpaperPlugin", "org.kde.image"], check=True)
    subprocess.run(base + ["--group", "Wallpaper", "--group", "org.kde.image", "--group", "General",
                           "--key", "Image", "file://" + t["still"]], check=True)


def apply_login(m: dict, t: dict) -> bool:
    """Copy the still to where the login screen (SDDM) reads it, if the system follows the
    desktop template (nixos/modules/login-screen.nix)."""
    dest = Path(m.get("loginImage") or "")
    if not dest.name or not dest.parent.is_dir() or not os.access(dest.parent, os.W_OK):
        return False
    fd, tmp = tempfile.mkstemp(dir=dest.parent, prefix=".login-")
    os.close(fd)
    shutil.copyfile(t["still"], tmp)
    os.chmod(tmp, 0o644)
    os.replace(tmp, dest)
    return True


# ---- clock

def clock_pieces(m: dict, layout: dict) -> list[dict]:
    """The rainmeter clock is drawn by two desktop widgets: the date block (left) and the time
    block (right), each placed over its part of the 1920x1080 design. Plasma keeps desktop widgets
    on a 16 px grid and moves overlapping ones, so the boxes are snapped and never overlap."""
    scale = m["screenWidth"] / 1920.0
    left, top, bottom, right = layout["left"], layout["top"], layout["bottom"], layout["right"]
    boxes = [
        (left - 20, top - 32, 512, bottom + 266 - (top - 32)),            # date, month, year, stats
        (right - 576, max(0, top - 64), 608, bottom + 26 - max(0, top - 64)),  # hour, minutes, AM/PM
    ]

    def grid(v: float) -> int:
        return 16 * int(v * scale / 16 + 0.5)
    out = []
    for x, y, w, h in boxes:
        gx, gy = grid(x), grid(y)
        out.append({"x": gx, "y": gy, "w": grid(x + w) - gx, "h": grid(y + h) - gy,
                    "originX": gx / scale, "originY": gy / scale, "scale": scale})
    return out


def apply_rainmeter(m: dict, layout: dict | None) -> None:
    """layout None: remove the clock widgets. Otherwise make the desktop hold exactly the clock
    pieces (in rainmeter mode the desktop's widget layout is fully declarative), then write the
    template's layout into them."""
    pid = m["clockPlugin"]
    want = clock_pieces(m, layout) if layout is not None else []
    enabled = "true" if layout is not None else "false"
    check = f"""
        var want = {json.dumps(want)}, ok = true;
        desktops().forEach(function (d) {{
            var ws = d.widgets(), mine = ws.filter(function (w) {{ return w.type == "{pid}"; }});
            if (mine.length != want.length || ({enabled} && ws.length > mine.length)) {{ ok = false; return; }}
            want.forEach(function (p) {{
                if (!mine.some(function (w) {{ var g = w.geometry;
                        return Math.abs(g.x - p.x) < 2 && Math.abs(g.y - p.y) < 2 &&
                               Math.abs(g.width - p.w) < 2 && Math.abs(g.height - p.h) < 2; }})) ok = false;
            }});
        }});
        print(ok ? "ok" : "fix");"""
    if plasma_script(check).strip() != "ok":
        log("placing the desktop clock widgets")
        plasma_script(f"""
            desktops().forEach(function (d) {{
                d.widgets().forEach(function (w) {{ if ({enabled} || w.type == "{pid}") w.remove(); }});
            }});""")
        time.sleep(3)        # removal finishes a moment later; adding at once squeezed the new pieces
        plasma_script(f"""
            var want = {json.dumps(want)};
            desktops().forEach(function (d) {{
                want.forEach(function (p) {{ d.addWidget("{pid}", p.x, p.y, p.w, p.h); }});
            }});""")
    if layout is None:
        return
    plasma_script(f"""
        var want = {json.dumps(want)}, layout = {json.dumps(json.dumps(layout))};
        desktops().forEach(function (d) {{
            d.widgets().forEach(function (w) {{
                if (w.type != "{pid}") return;
                var g = w.geometry;
                want.forEach(function (p) {{
                    if (Math.abs(g.x - p.x) < 2 && Math.abs(g.y - p.y) < 2) {{
                        w.currentConfigGroup = ["General"];
                        w.writeConfig("originX", p.originX);
                        w.writeConfig("originY", p.originY);
                        w.writeConfig("scale", p.scale);
                        w.writeConfig("ring", true);
                        w.writeConfig("layout", layout);
                        w.reloadConfig();
                    }}
                }});
            }});
        }});""")


def lua(v) -> str:
    if isinstance(v, bool):
        return "true" if v else "false"
    if v is None:
        return "nil"
    if isinstance(v, (int, float)):
        return repr(v)
    if isinstance(v, str):
        return json.dumps(v)
    if isinstance(v, list):
        return "{ " + ", ".join(lua(x) for x in v) + " }"
    return "{ " + ", ".join(f"{k} = {lua(x)}" for k, x in v.items()) + " }"


def rgb(hexcolor: str) -> list[float]:
    h = hexcolor.lstrip("#")
    return [round(int(h[i:i + 2], 16) / 255, 3) for i in (0, 2, 4)]


def apply_conky(m: dict, layout: dict | None) -> None:
    if layout is not None:
        ring = layout.get("ring")
        STATE_DIR.mkdir(parents=True, exist_ok=True)
        tmp = CONKY_LAYOUT.with_suffix(".tmp")
        data = {k: layout[k] for k in ("top", "bottom", "left", "right", "statsGap", "statsRow",
                                       "statsColumns", "statsColumnStep") if layout.get(k) is not None}
        data["ink"], data["accent"] = rgb(layout["ink"]), rgb(layout["accent"])
        data["ring"] = False if ring is None else {      # false: no ring (nil would mean the default)
            "cx": ring["x"], "cy": ring["y"], "r": ring["radius"],
            "arcs": [{"from": a, "to": b} for a, b in ring["arcs"]]}
        tmp.write_text("-- written by desktop-template (wms/switcher): the template's clock layout\n"
                       "return " + lua(data) + "\n")
        tmp.replace(CONKY_LAYOUT)
    if "conky" in m.get("clocks", CLOCKS):
        subprocess.run(["systemctl", "--user", "start" if layout is not None else "stop", "conky.service"],
                       capture_output=True)


def apply_clock(m: dict, t: dict, clock: str) -> None:
    layout = t["clock"]
    apply_rainmeter(m, layout if clock == "rainmeter" else None)
    apply_conky(m, layout if clock == "conky" else None)


def apply_all(m: dict, parts=("wallpaper", "lockscreen", "login", "clock")) -> dict:
    e = effective(m)
    t = m["templates"][e["template"]]
    done = {}
    for part in parts:
        try:
            if part == "wallpaper":
                done[part] = apply_wallpaper(m, t, e["wallpaperMode"])
            elif part == "lockscreen":
                apply_lockscreen(t)
                done[part] = "ok"
            elif part == "login":
                done[part] = "ok" if apply_login(m, t) else "skipped (set by the system)"
            elif part == "clock":
                apply_clock(m, t, e["clock"])
                done[part] = e["clock"]
        except (RuntimeError, OSError, subprocess.SubprocessError) as ex:
            done[part] = f"failed: {ex}"
            log(part, "failed:", ex)
    log(f"{e['template']} ({e['wallpaperMode']} wallpaper, {e['clock']} clock):",
        ", ".join(f"{k} {v}" for k, v in done.items()))
    return done


# ---------------------------------------------------------------------------------------- commands

def status(m: dict) -> dict:
    e = effective(m)
    return {
        "effective": e,
        "declared": m["declared"],
        "clocks": m.get("clocks", list(CLOCKS)),
        "modes": list(MODES),
        "templates": [dict(id=k, name=t["name"], description=t["description"], still=t["still"],
                           clockNote=t.get("clockNote", ""), active=(k == e["template"]))
                      for k, t in sorted(m["templates"].items(), key=lambda kv: kv[1]["name"])],
    }


def cmd_apply(m: dict, a) -> int:
    c = choices()
    changed = []
    for key, value in (("template", a.template), ("wallpaperMode", a.wallpaper_mode), ("clock", a.clock)):
        if value is None:
            continue
        if m["declared"].get(key) is not None:
            print(f"{key} is set by your Nix configuration (custom.desktop.{key}); change it in home.nix.",
                  file=sys.stderr)
            return 1
        if not valid(m, key, value):
            print(f"unknown {key}: {value}", file=sys.stderr)
            return 2
        c[key] = value
        changed.append(key)
    save_choices(c)
    parts = set()
    if not changed:
        parts = {"wallpaper", "lockscreen", "login", "clock"}
    if "template" in changed:
        parts |= {"wallpaper", "lockscreen", "login", "clock"}
    if "wallpaperMode" in changed:
        parts.add("wallpaper")
    if "clock" in changed:
        parts.add("clock")
    order = [p for p in ("wallpaper", "lockscreen", "login", "clock") if p in parts]
    done = apply_all(m, order)
    return 1 if any(str(v).startswith("failed") for v in done.values()) else 0


def cmd_daemon(m: dict) -> int:
    if not wait_for_plasmashell():
        log("plasmashell did not start")
        return 1
    time.sleep(5)            # let plasma-manager's login scripts finish first
    apply_all(m)
    last = wallpaper_kind(effective(m)["wallpaperMode"])
    mon = subprocess.Popen(["gdbus", "monitor", "--system", "--dest", "net.hadess.PowerProfiles",
                            "--object-path", "/net/hadess/PowerProfiles"],
                           stdout=subprocess.PIPE, text=True)
    for line in mon.stdout:
        if "ActiveProfile" not in line:
            continue
        m = manifest()       # pick up a new Home Manager generation
        e = effective(m)
        if e["wallpaperMode"] != "power":
            continue
        kind = wallpaper_kind("power")
        if kind != last:
            try:
                apply_wallpaper(m, m["templates"][e["template"]], "power")
                last = kind
                log(f"power profile changed: {kind} wallpaper")
            except (RuntimeError, OSError) as ex:
                log("wallpaper failed:", ex)
    return 0


def main(argv=None) -> int:
    p = argparse.ArgumentParser(prog="desktop-template", description=__doc__.split("\n\n")[0])
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("list")
    st = sub.add_parser("status")
    st.add_argument("--json", action="store_true")
    ap = sub.add_parser("apply")
    ap.add_argument("--template")
    ap.add_argument("--wallpaper-mode", choices=MODES)
    ap.add_argument("--clock", choices=CLOCKS)
    sub.add_parser("daemon")
    a = p.parse_args(argv)
    m = manifest()
    if a.cmd == "list":
        for t in status(m)["templates"]:
            print(f"{'*' if t['active'] else ' '} {t['id']:28} {t['name']} - {t['description']}")
        return 0
    if a.cmd == "status":
        s = status(m)
        if a.json:
            print(json.dumps(s))
        else:
            for k in KEYS:
                src = "set in Nix" if m["declared"].get(k) is not None else "your choice"
                print(f"{k:14} {s['effective'][k]:28} ({src})")
        return 0
    if a.cmd == "apply":
        return cmd_apply(m, a)
    return cmd_daemon(m)


if __name__ == "__main__":
    sys.exit(main())
