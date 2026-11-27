"""Vẽ icon app Việt Đi (la bàn trên nền teal) và xuất ra mọi nền tảng.

Không dùng flutter_launcher_icons để khỏi thêm gói; chạy lại khi đổi màu chính:
    python tool/make_app_icon.py
"""

import math
import re
from pathlib import Path

from PIL import Image, ImageDraw

TEAL = (15, 118, 110, 255)
WHITE = (255, 255, 255, 255)
AMBER = (229, 154, 11, 255)
MASTER = 1024
SCALE = 4  # vẽ to rồi thu nhỏ để viền mượt

ROOT = Path(__file__).resolve().parent.parent
ANDROID_RES = ROOT / "android" / "app" / "src" / "main" / "res"
ANDROID_DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def compass(draw: ImageDraw.ImageDraw, cx: float, cy: float, r: float) -> None:
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), outline=WHITE, width=round(r * 0.12))
    needle, half = r * 0.72, r * 0.2
    angle = math.radians(45)
    dx, dy = math.cos(angle), -math.sin(angle)
    px, py = -dy, dx
    tip = (cx + dx * needle, cy + dy * needle)
    tail = (cx - dx * needle, cy - dy * needle)
    left = (cx + px * half, cy + py * half)
    right = (cx - px * half, cy - py * half)
    draw.polygon([tip, left, right], fill=AMBER)
    draw.polygon([tail, left, right], fill=WHITE)
    dot = r * 0.08
    draw.ellipse((cx - dot, cy - dot, cx + dot, cy + dot), fill=TEAL)


def render(background: bool, glyph_ratio: float) -> Image.Image:
    big = MASTER * SCALE
    img = Image.new("RGBA", (big, big), TEAL if background else (0, 0, 0, 0))
    compass(ImageDraw.Draw(img), big / 2, big / 2, big * glyph_ratio / 2)
    return img.resize((MASTER, MASTER), Image.LANCZOS)


def save(img: Image.Image, path: Path, size: int, opaque: bool = False) -> None:
    out = img.resize((size, size), Image.LANCZOS)
    if opaque:
        out = out.convert("RGB")
    path.parent.mkdir(parents=True, exist_ok=True)
    out.save(path)


def android(full: Image.Image, foreground: Image.Image) -> None:
    for name, factor in ANDROID_DENSITIES.items():
        save(full, ANDROID_RES / f"mipmap-{name}" / "ic_launcher.png", round(48 * factor))
        save(
            foreground,
            ANDROID_RES / f"drawable-{name}" / "ic_launcher_foreground.png",
            round(108 * factor),
        )
    (ANDROID_RES / "mipmap-anydpi-v26").mkdir(exist_ok=True)
    (ANDROID_RES / "mipmap-anydpi-v26" / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
        "</adaptive-icon>\n",
        encoding="utf-8",
    )
    (ANDROID_RES / "values" / "colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        '    <color name="ic_launcher_background">#0F766E</color>\n'
        "</resources>\n",
        encoding="utf-8",
    )


def by_filename(full: Image.Image, folder: Path, opaque: bool) -> None:
    """Ghi đè từng icon có sẵn, cỡ đọc từ tên file (Icon-App-20x20@3x, app_icon_64…)."""
    for path in folder.glob("*.png"):
        match = re.search(r"(\d+(?:\.\d+)?)x\1@(\d)x", path.name)
        if match:
            size = round(float(match.group(1)) * int(match.group(2)))
        else:
            size = int(re.search(r"(\d+)", path.stem).group(1))
        save(full, path, size, opaque)


def main() -> None:
    icon_dir = ROOT / "assets" / "icon"
    full = render(background=True, glyph_ratio=0.62)
    # Icon thích ứng Android chỉ chắc chắn hiện vùng giữa 66% nên la bàn nhỏ hơn.
    foreground = render(background=False, glyph_ratio=0.46)
    save(full, icon_dir / "app_icon.png", MASTER)
    save(foreground, icon_dir / "app_icon_foreground.png", MASTER)

    android(full, foreground)
    by_filename(full, ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset", opaque=True)
    by_filename(full, ROOT / "macos" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset", opaque=False)
    by_filename(full, ROOT / "web" / "icons", opaque=False)
    save(full, ROOT / "web" / "favicon.png", 32)
    full.save(
        ROOT / "windows" / "runner" / "resources" / "app_icon.ico",
        sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)],
    )


if __name__ == "__main__":
    main()
