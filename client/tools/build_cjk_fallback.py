import os
import re
from fontTools.ttLib import TTFont
from fontTools.subset import Subsetter, Options

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOC_FILE = os.path.join(ROOT, "scripts", "autoloads", "LocalizationManager.gd")
SRC_FONT = "/System/Library/Fonts/STHeiti Medium.ttc"
OUT_FONT = os.path.join(ROOT, "assets", "fonts", "CJKFallback.ttf")


def main() -> None:
    with open(LOC_FILE, "r", encoding="utf-8") as f:
        text = f.read()

    chars = set()
    for ch in text:
        if ord(ch) >= 0x80:
            chars.add(ch)
    for extra in "↑↓←→✓✗!?,.:;-+/%()[]0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz ":
        chars.add(extra)

    font = TTFont(SRC_FONT, fontNumber=0)
    opts = Options()
    opts.layout_features = ["*"]
    opts.name_IDs = ["*"]
    opts.notdef_outline = True
    subsetter = Subsetter(options=opts)
    subsetter.populate(text="".join(sorted(chars)))
    subsetter.subset(font)

    os.makedirs(os.path.dirname(OUT_FONT), exist_ok=True)
    font.save(OUT_FONT)
    size_kb = os.path.getsize(OUT_FONT) / 1024.0
    print(f"Wrote {OUT_FONT} ({size_kb:.1f} KB, {len(chars)} unique chars)")


if __name__ == "__main__":
    main()
