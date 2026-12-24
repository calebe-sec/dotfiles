#!/usr/bin/env python3
"""Transforma as cores pastel do matugen em neon e grava para hyprlock e SDDM."""
import colorsys, json, pathlib, re, shutil

home = pathlib.Path.home()
src = home / ".cache/wallpicker-colors.json"
try:
    primary = json.loads(src.read_text())["primary"].lstrip("#")
except (OSError, KeyError, ValueError):
    primary = "bd00ff"

hue = colorsys.rgb_to_hls(*(int(primary[i:i + 2], 16) / 255 for i in (0, 2, 4)))[0]

def neon(h, light=0.58):
    return "".join(f"{round(c * 255):02x}" for c in colorsys.hls_to_rgb(h % 1, light, 1.0))

a, b, y = neon(hue), neon(hue + 0.42, 0.55), "fcee0a"

lock = home / ".config/hypr/hyprlock"
lock.mkdir(parents=True, exist_ok=True)
(lock / "colors.conf").write_text(
    f"$primary = rgba({a}ff)\n$tertiary = rgba({b}ff)\n$yellow = rgba({y}ff)\n"
    f"$text = rgba(eafcffff)\n$card = rgba(07060fd9)\n"
    f"$primary_soft = rgba({a}88)\n$tertiary_soft = rgba({b}88)\n")
(home / ".cache").mkdir(exist_ok=True)
(home / ".cache/lock-colors.sh").write_text(f'GREEN="#{a}"\nDIM="#6b6f8a"\nAMBER="#{y}"\n')

rofi = home / ".config/rofi"
rofi.mkdir(parents=True, exist_ok=True)
(rofi / "cyber-colors.rasi").write_text(f"* {{ neon: #{a}; neon2: #{b}; yellow: #{y}; }}\n")
(home / ".cache/neon.json").write_text(json.dumps({"primary": f"#{a}", "second": f"#{b}"}))

shared = pathlib.Path("/var/lib/nixhud")
if shared.is_dir():
    # copia sua coleção para onde o SDDM consegue ler (usada no mode=random)
    try:
        text = (home / ".config/scripts/wallpicker.sh").read_text()
        folder = re.search(r'^export WALL_DIR="(.*)"', text, re.M).group(1).replace("$HOME", str(home))
    except (OSError, AttributeError):
        folder = str(home / "Pictures/Wallpapers")
    walls = shared / "walls"
    walls.mkdir(exist_ok=True)
    walls.chmod(0o755)
    images = sorted(p for p in pathlib.Path(folder).glob("*")
                    if p.suffix.lower() in (".jpg", ".jpeg", ".png"))[:40]
    copies = []
    for i, img in enumerate(images):
        dst = walls / f"w{i:02d}{img.suffix.lower()}"
        stamp = img.stat().st_mtime
        if not dst.exists() or dst.stat().st_size != img.stat().st_size or dst.stat().st_mtime != stamp:
            shutil.copy2(img, dst)
            dst.chmod(0o644)
        copies.append(str(dst))
    for old in walls.iterdir():
        if str(old) not in copies:
            old.unlink()
    (shared / "theme.conf.user").write_text(
        f"[General]\naccent=#{a}\nsecond=#{b}\nbackground=/var/lib/nixhud/wallpaper\nwalls={'|'.join(copies)}\n")
