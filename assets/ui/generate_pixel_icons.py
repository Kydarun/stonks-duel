#!/usr/bin/env python3
"""
Generates 16-bit retro arcade pixel icons (24x24 and 32x32)
for Stonks Duel in Godot 4, matching the approved wireframes.
"""
from PIL import Image, ImageDraw

def create_coin_icon(path="assets/ui/icons/coin.png", size=24):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Gold arcade coin with bevel
    d.ellipse([2, 2, size - 3, size - 3], fill=(255, 213, 79, 255), outline=(180, 130, 20, 255), width=2)
    d.ellipse([5, 5, size - 6, size - 6], outline=(255, 240, 150, 255), width=1)
    # Inner '$' or pixel star
    cx, cy = size // 2, size // 2
    d.line([cx, cy - 4, cx, cy + 4], fill=(180, 130, 20, 255), width=1)
    d.line([cx - 2, cy - 2, cx + 2, cy - 2], fill=(180, 130, 20, 255), width=1)
    d.line([cx - 2, cy + 2, cx + 2, cy + 2], fill=(180, 130, 20, 255), width=1)
    img.save(path, "PNG")

def create_gem_icon(path="assets/ui/icons/gem.png", size=24):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Faceted sapphire polygon
    points = [
        (6, 4), (size - 7, 4), (size - 3, 10), (size // 2, size - 3), (2, 10)
    ]
    d.polygon(points, fill=(41, 182, 246, 255), outline=(2, 119, 189, 255))
    # Facet highlights
    d.line([(6, 4), (8, 10), (size // 2, size - 3)], fill=(179, 229, 252, 255), width=1)
    d.line([(size - 7, 4), (size - 9, 10), (size // 2, size - 3)], fill=(1, 87, 155, 255), width=1)
    d.line([(2, 10), (size - 3, 10)], fill=(129, 212, 250, 255), width=1)
    img.save(path, "PNG")

def create_trophy_icon(path="assets/ui/icons/trophy.png", size=24):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Cup body
    d.polygon([(5, 4), (size - 6, 4), (size - 8, 14), (size // 2, 16), (7, 14)], fill=(255, 213, 79, 255), outline=(180, 130, 20, 255))
    # Handles
    d.line([(4, 5), (2, 7), (2, 10), (5, 12)], fill=(255, 213, 79, 255), width=1)
    d.line([(size - 5, 5), (size - 3, 7), (size - 3, 10), (size - 6, 12)], fill=(255, 213, 79, 255), width=1)
    # Stem & base
    d.rectangle([size // 2 - 1, 16, size // 2, 18], fill=(180, 130, 20, 255))
    d.rectangle([6, 19, size - 7, 21], fill=(255, 213, 79, 255), outline=(180, 130, 20, 255))
    # Shine highlight
    d.line([(7, 5), (7, 11)], fill=(255, 255, 255, 200), width=1)
    img.save(path, "PNG")

def create_crown_icon(path="assets/ui/icons/crown.png", size=24):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # 3-peak golden crown
    points = [
        (4, 18), (size - 5, 18), (size - 4, 8), (size // 2 + 2, 13), 
        (size // 2, 6), (size // 2 - 3, 13), (3, 8)
    ]
    d.polygon(points, fill=(255, 213, 79, 255), outline=(180, 130, 20, 255))
    # Jewels
    d.point((size // 2, 8), fill=(255, 23, 68, 255))
    d.point((5, 10), fill=(0, 229, 255, 255))
    d.point((size - 6, 10), fill=(0, 229, 255, 255))
    img.save(path, "PNG")

def create_vs_badge(path="assets/ui/icons/vs_badge.png", size=48):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Electric neon VS emblem
    # Magenta/cyan glow polygon
    d.polygon([(size//2, 2), (size - 4, size//2), (size//2, size - 3), (3, size//2)], fill=(18, 22, 34, 240), outline=(224, 64, 251, 255), width=2)
    # Lightning spark lines
    d.line([(size//2 - 6, 4), (size//2 + 8, size//2), (size//2 - 4, size - 6)], fill=(0, 229, 255, 255), width=2)
    # Pixel 'V'
    d.line([(12, 17), (17, 31), (22, 17)], fill=(0, 229, 255, 255), width=3)
    # Pixel 'S'
    d.line([(26, 18), (35, 18)], fill=(224, 64, 251, 255), width=2)
    d.line([(26, 18), (26, 24)], fill=(224, 64, 251, 255), width=2)
    d.line([(26, 24), (35, 24)], fill=(224, 64, 251, 255), width=2)
    d.line([(35, 24), (35, 30)], fill=(224, 64, 251, 255), width=2)
    d.line([(26, 30), (35, 30)], fill=(224, 64, 251, 255), width=2)
    img.save(path, "PNG")

def create_asset_icons():
    # 1. STNK: Rocket + Green Bullish Bars
    img = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Green volume bars
    d.rectangle([14, 16, 17, 24], fill=(0, 230, 118, 255))
    d.rectangle([19, 10, 22, 24], fill=(0, 230, 118, 255))
    d.rectangle([24, 4, 27, 24], fill=(0, 230, 118, 255))
    # Rocket body
    d.polygon([(4, 18), (12, 10), (16, 6), (14, 4), (10, 4), (4, 10)], fill=(255, 255, 255, 255), outline=(220, 20, 60, 255))
    # Rocket flame
    d.polygon([(2, 20), (5, 17), (3, 15)], fill=(255, 160, 0, 255))
    img.save("assets/ui/icons/asset_stnk.png", "PNG")

    # 2. CRYP: Digital Neon Token
    img = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([2, 2, 25, 25], outline=(0, 229, 255, 255), width=2, fill=(18, 22, 34, 255))
    # Digital chip lines
    d.line([14, 5, 14, 22], fill=(0, 229, 255, 255), width=2)
    d.line([9, 9, 18, 9], fill=(0, 229, 255, 255), width=2)
    d.line([9, 14, 18, 14], fill=(0, 229, 255, 255), width=2)
    d.line([9, 19, 18, 19], fill=(0, 229, 255, 255), width=2)
    img.save("assets/ui/icons/asset_cryp.png", "PNG")

    # 3. FOREX: Currency Globe
    img = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([3, 3, 24, 24], outline=(79, 195, 247, 255), width=2, fill=(18, 22, 34, 255))
    d.ellipse([8, 3, 19, 24], outline=(79, 195, 247, 200), width=1)
    d.line([3, 14, 24, 14], fill=(79, 195, 247, 200), width=1)
    # Currency markers
    d.point((14, 9), fill=(255, 213, 79, 255))
    d.point((14, 18), fill=(255, 213, 79, 255))
    img.save("assets/ui/icons/asset_forex.png", "PNG")

    # 4. GOLD: Bullion Bars
    img = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Bottom bar
    d.polygon([(2, 20), (16, 20), (19, 15), (5, 15)], fill=(255, 193, 7, 255), outline=(180, 130, 20, 255))
    d.polygon([(16, 20), (22, 17), (19, 15)], fill=(230, 150, 0, 255))
    # Top bar
    d.polygon([(8, 13), (20, 13), (23, 8), (11, 8)], fill=(255, 224, 130, 255), outline=(180, 130, 20, 255))
    d.polygon([(20, 13), (25, 10), (23, 8)], fill=(230, 150, 0, 255))
    img.save("assets/ui/icons/asset_gold.png", "PNG")

def create_nav_icons():
    # STATS: Telemetry Analytics Chart
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.line([3, 3, 3, 20, 21, 20], fill=(144, 164, 174, 255), width=2)
    d.line([(5, 16), (9, 11), (13, 14), (19, 6)], fill=(0, 229, 255, 255), width=2)
    d.point((19, 6), fill=(255, 255, 255, 255))
    img.save("assets/ui/icons/tab_stats.png", "PNG")

    # DUEL: Crossed Swords
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.line([(4, 4), (20, 20)], fill=(255, 213, 79, 255), width=2)
    d.line([(4, 20), (20, 4)], fill=(255, 213, 79, 255), width=2)
    d.point((4, 4), fill=(255, 255, 255, 255))
    d.point((20, 4), fill=(255, 255, 255, 255))
    # Guards
    d.line([(5, 17), (7, 19)], fill=(180, 130, 20, 255), width=2)
    d.line([(17, 19), (19, 17)], fill=(180, 130, 20, 255), width=2)
    img.save("assets/ui/icons/tab_duel.png", "PNG")

    # RANKS: Podium / Medal
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Center #1 podium
    d.rectangle([8, 8, 15, 20], fill=(255, 213, 79, 255), outline=(180, 130, 20, 255))
    # Left #2 podium
    d.rectangle([2, 12, 7, 20], fill=(207, 216, 220, 255), outline=(144, 164, 174, 255))
    # Right #3 podium
    d.rectangle([16, 15, 21, 20], fill=(205, 127, 50, 255), outline=(140, 80, 20, 255))
    # Star on 1st
    d.point((11, 11), fill=(255, 255, 255, 255))
    d.point((12, 11), fill=(255, 255, 255, 255))
    img.save("assets/ui/icons/tab_ranks.png", "PNG")

    # SHOP: Storefront
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Awning
    d.polygon([(3, 9), (21, 9), (19, 5), (5, 5)], fill=(224, 64, 251, 255), outline=(156, 39, 176, 255))
    # Shop base
    d.rectangle([4, 10, 20, 19], fill=(26, 32, 48, 255), outline=(144, 164, 174, 255))
    # Door
    d.rectangle([10, 13, 14, 19], fill=(18, 22, 34, 255))
    img.save("assets/ui/icons/tab_shop.png", "PNG")

    # LOCK: Padlock
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Shackle
    d.arc([4, 2, 11, 10], start=180, end=0, fill=(144, 164, 174, 255), width=2)
    # Body
    d.rectangle([3, 7, 12, 14], fill=(255, 213, 79, 255), outline=(180, 130, 20, 255))
    d.point((7, 10), fill=(8, 10, 16, 255))
    d.line([(7, 10), (7, 12)], fill=(8, 10, 16, 255), width=1)
    img.save("assets/ui/icons/lock_icon.png", "PNG")

if __name__ == "__main__":
    create_coin_icon()
    create_gem_icon()
    create_trophy_icon()
    create_crown_icon()
    create_vs_badge()
    create_asset_icons()
    create_nav_icons()
    print("Successfully generated all pixel icons!")
