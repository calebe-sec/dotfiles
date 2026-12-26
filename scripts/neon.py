#!/usr/bin/env python3
"""Suaviza as cores do matugen e grava para os widgets, hyprlock e SDDM."""
import colorsys, json, pathlib, re, shutil, subprocess

home = pathlib.Path.home()
src = home / ".cache/wallpicker-colors.json"
try:
    primary = json.loads(src.read_text())["primary"].lstrip("#")
except (OSError, KeyError, ValueError):
    primary = "bd00ff"

hue, light, sat = colorsys.rgb_to_hls(*(int(primary[i:i + 2], 16) / 255 for i in (0, 2, 4)))

def soft(h, l=0.78):
    return "".join(f"{round(c * 255):02x}" for c in colorsys.hls_to_rgb(h % 1, l, min(sat, 0.6)))

a, b, y = soft(hue), soft(hue + 0.08, 0.66), "ffc46b"

def accent_of(img, fallback):
    """Cor de destaque suave, tirada da própria imagem (ImageMagick)."""
    try:
        out = subprocess.run(["magick", f"{img}[0]", "-resize", "64x64!", "-colors", "8",
                              "-depth", "8", "-format", "%c", "histogram:info:-"],
                             capture_output=True, text=True, timeout=20, check=True).stdout
    except (OSError, subprocess.SubprocessError):
        return fallback
    best, score = None, 0.0
    for count, code in re.findall(r"(\d+):.*?#([0-9A-Fa-f]{6})", out):
        rgb = [int(code[i:i + 2], 16) / 255 for i in (0, 2, 4)]
        h, s, v = colorsys.rgb_to_hsv(*rgb)
        value = int(count) ** 0.5 * s * v
        if value > score:
            best, score = h, value
    if best is None:
        return "#d8dbe6"  # imagem sem cor: destaque neutro
    return "#" + "".join(f"{round(c * 255):02x}" for c in colorsys.hls_to_rgb(best, 0.80, 0.55))

lock = home / ".config/hypr/hyprlock"
lock.mkdir(parents=True, exist_ok=True)
try:
    current = (home / ".cache/current_wallpaper").read_text().strip()
except OSError:
    current = ""
wall_line = f"$wallpaper = {current.replace('#', '##')}\n" if current else ""
(lock / "colors.conf").write_text(
    wall_line +
    f"$primary = rgba({a}ff)\n$tertiary = rgba({b}ff)\n$yellow = rgba({y}ff)\n"
    f"$text = rgba(eef0f8ff)\n$card = rgba(0d0f16b3)\n"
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
    accents = [accent_of(c, f"#{a}") for c in copies]
    now_accent = accent_of(current, f"#{a}") if current else f"#{a}"
    (shared / "theme.conf.user").write_text(
        f"[General]\naccent={now_accent}\nbackground=/var/lib/nixhud/wallpaper\n"
        f"walls={'|'.join(copies)}\naccents={'|'.join(accents)}\n")
