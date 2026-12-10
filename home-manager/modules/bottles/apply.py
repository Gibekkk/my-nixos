# Applies the bottle settings declared in custom.bottles (bottles.nix).
# Runs INSIDE the Bottles flatpak (fed on stdin, spec as argv[1]) so it can use
# Bottles' own backend: the result is the same as changing it in the GUI.
import json
import os
import subprocess
import sys

sys.path.insert(0, "/app/share/bottles")

from gi.repository import Gio  # noqa: E402

from bottles.backend.managers.manager import Manager  # noqa: E402
from bottles.backend.utils.manager import ManagerUtils  # noqa: E402
from bottles.backend.wine.drives import Drives  # noqa: E402
from bottles.backend.wine.reg import Reg  # noqa: E402
from bottles.backend.wine.regkeys import RegKeys  # noqa: E402

spec = json.loads(sys.argv[1])
only = set(sys.argv[2].split(",")) if len(sys.argv) > 2 and sys.argv[2] else None


def log(name, msg):
    print(f"[{name}] {msg}", flush=True)


mgr = Manager(g_settings=Gio.Settings.new("com.usebottles.bottles"), is_cli=True)
mgr.check_runners()
mgr.check_bottles(silent=True)
failed = False

for name, want in spec.items():
    if only is not None and name not in only:
        continue
    cfg = mgr.local_bottles.get(name)
    if cfg is None:
        log(name, "bottle not found; create it in Bottles first (skipped)")
        failed = True
        continue

    # runner (bottles-cli does the runner switch + prefix update correctly)
    runner = want.get("runner")
    if runner and cfg.Runner != runner:
        if runner not in mgr.runners_available:
            log(name, f"installing runner {runner}")
            mgr.component_manager.install("runner", runner)
            mgr.check_runners()
        log(name, f"runner {cfg.Runner} -> {runner}")
        subprocess.run(["bottles-cli", "edit", "-b", name, "--runner", runner], check=False)
        mgr.check_bottles(silent=True)
        cfg = mgr.local_bottles[name]

    for comp in ("dxvk", "vkd3d"):
        val = want.get(comp)
        if val is not None and bool(getattr(cfg.Parameters, comp)) != val:
            log(name, f"{comp} -> {val}")
            mgr.set_graphics_component(cfg, comp, val)
            mgr.check_bottles(silent=True)
            cfg = mgr.local_bottles[name]

    win = want.get("windows")
    if win and cfg.Windows != win:
        log(name, f"windows {cfg.Windows} -> {win}")
        RegKeys(cfg).set_windows(win)
        mgr.update_config(cfg, "Windows", win)
        cfg = mgr.local_bottles[name]

    for dep in want.get("dependencies", []):
        if dep not in cfg.Installed_Dependencies:
            log(name, f"installing dependency {dep}")
            res = mgr.dependency_manager.install(cfg, [dep, {}])
            if not res.status:
                log(name, f"dependency {dep} failed: {res.message}")
                failed = True
            mgr.check_bottles(silent=True)
            cfg = mgr.local_bottles[name]

    bottle_path = ManagerUtils.get_bottle_path(cfg)
    for letter, path in want.get("drives", {}).items():
        link = os.path.join(bottle_path, "dosdevices", f"{letter.lower()}:")
        if not os.path.islink(link) or os.readlink(link) != path:
            log(name, f"drive {letter.upper()}: -> {path}")
            Drives(cfg).set_drive_path(letter.lower(), path)

    # registry: only re-run reg.exe when the declared set changed
    reg = want.get("registry", [])
    stamp = os.path.join(bottle_path, ".declarative-registry.json")
    try:
        old = json.load(open(stamp))
    except Exception:
        old = None
    if reg and reg != old:
        r = Reg(cfg)
        for e in reg:
            log(name, f"registry {e['key']}\\{e['value']} = {e['data']}")
            r.add(e["key"], e["value"], str(e["data"]), e.get("type"))
        json.dump(reg, open(stamp, "w"))

    log(name, "up to date")

sys.exit(1 if failed else 0)
