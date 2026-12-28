#!/usr/bin/env python3
"""
Generates additional utility pixel icons:
- Settings gear
- Chevron left / right
- Private room key
- Bot / AI icon
"""
from PIL import Image, ImageDraw

def create_settings_icon(path="assets/ui/icons/icon_settings.png", size=24):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, cy = size // 2, size // 2
    # Gear outer circle
    d.ellipse([cx - 7, cy - 7, cx + 7, cy + 7], fill=(144, 164, 174, 255))
    # Teeth (cross and diagonals)
    d.rectangle([cx - 9, cy - 2, cx + 9, cy + 2], fill=(144, 164, 174, 255))
    d.rectangle([cx - 2, cy - 9, cx + 2, cy + 9], fill=(144, 164, 174, 255))
    # Center hole
    d.ellipse([cx - 3, cy - 3, cx + 3, cy + 3], fill=(26, 32, 48, 255))
    img.save(path, "PNG")

def create_chevrons():
    # Chevron Left
    img_l = Image.new("RGBA", (16, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img_l)
    d.line([(11, 4), (5, 12), (11, 20)], fill=(0, 229, 255, 255), width=2)
    img_l.save("assets/ui/icons/chevron_left.png", "PNG")

    # Chevron Right
    img_r = Image.new("RGBA", (16, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img_r)
    d.line([(5, 4), (11, 12), (5, 20)], fill=(0, 229, 255, 255), width=2)
    img_r.save("assets/ui/icons/chevron_right.png", "PNG")

def create_key_icon(path="assets/ui/icons/key_icon.png", size=20):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Golden key
    d.ellipse([3, 4, 10, 11], outline=(255, 213, 79, 255), width=2)
    # Shaft
    d.line([(9, 10), (17, 18)], fill=(255, 213, 79, 255), width=2)
    # Teeth
    d.line([(14, 15), (17, 13)], fill=(255, 213, 79, 255), width=2)
    d.line([(16, 17), (18, 15)], fill=(255, 213, 79, 255), width=2)
    img.save(path, "PNG")

def create_bot_icon(path="assets/ui/icons/bot_icon.png", size=20):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Antenna
    d.line([10, 2, 10, 5], fill=(0, 229, 255, 255), width=1)
    d.point((10, 1), fill=(255, 23, 68, 255))
    # Head
    d.rectangle([4, 6, 16, 16], fill=(34, 42, 62, 255), outline=(0, 229, 255, 255), width=1)
    # Eyes
    d.point((7, 10), fill=(0, 230, 118, 255))
    d.point((13, 10), fill=(0, 230, 118, 255))
    # Mouth
    d.line([7, 14, 13, 14], fill=(0, 229, 255, 255), width=1)
    img.save(path, "PNG")

if __name__ == "__main__":
    create_settings_icon()
    create_chevrons()
    create_key_icon()
    create_bot_icon()
    print("Created utility icons successfully!")
