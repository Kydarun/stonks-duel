#!/usr/bin/env python3
"""
Generates 16-bit pixel-art 9-patch frames, panels, and button textures
for Stonks Duel in Godot 4.
"""
from PIL import Image, ImageDraw

def create_9patch_panel(filename, border_color, bg_color, size=(32, 32), border_width=2, radius=4):
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    w, h = size
    
    # Outer border rounded rectangle
    draw.rounded_rectangle([0, 0, w - 1, h - 1], radius=radius, outline=border_color, width=border_width, fill=bg_color)
    img.save(filename, "PNG")

def create_arcade_button(filename, top_color, face_color, shadow_color, border_color, size=(32, 24), pressed=False):
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    w, h = size
    
    # Border
    draw.rounded_rectangle([0, 0, w - 1, h - 1], radius=3, fill=border_color)
    
    if not pressed:
        # 3D bevel: bottom shadow
        draw.rounded_rectangle([1, 1, w - 2, h - 2], radius=2, fill=shadow_color)
        # Face
        draw.rounded_rectangle([1, 1, w - 2, h - 4], radius=2, fill=face_color)
        # Top highlight line
        draw.line([3, 2, w - 4, 2], fill=top_color, width=1)
    else:
        # Pressed state (recessed)
        draw.rounded_rectangle([1, 2, w - 2, h - 2], radius=2, fill=shadow_color)
        draw.rounded_rectangle([1, 3, w - 2, h - 2], radius=2, fill=face_color)
        
    img.save(filename, "PNG")

def create_anchor_handle(filename, size=24):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Outer cyan halo
    draw.ellipse([0, 0, size - 1, size - 1], fill=(0, 229, 255, 60))
    # Outer solid cyan ring
    draw.ellipse([3, 3, size - 4, size - 4], outline=(0, 229, 255, 255), width=2, fill=(18, 22, 34, 255))
    # Inner glowing dot
    draw.ellipse([size//2 - 3, size//2 - 3, size//2 + 2, size//2 + 2], fill=(0, 229, 255, 255))
    draw.point((size//2 - 1, size//2 - 1), fill=(255, 255, 255, 255))
    img.save(filename, "PNG")

def create_slider_thumb(filename, size=(16, 24)):
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    w, h = size
    
    # 16-bit arcade slider handle
    draw.rounded_rectangle([0, 0, w - 1, h - 1], radius=2, fill=(8, 10, 16, 255), outline=(0, 229, 255, 255), width=1)
    draw.rounded_rectangle([2, 2, w - 3, h - 3], radius=1, fill=(26, 32, 48, 255))
    # Grip ridges
    draw.line([4, h//2 - 4, w - 5, h//2 - 4], fill=(0, 229, 255, 200), width=1)
    draw.line([4, h//2,     w - 5, h//2],     fill=(0, 229, 255, 200), width=1)
    draw.line([4, h//2 + 4, w - 5, h//2 + 4], fill=(0, 229, 255, 200), width=1)
    img.save(filename, "PNG")

if __name__ == "__main__":
    # Panels
    create_9patch_panel("assets/ui/panels/card_panel_cyan.png", border_color=(0, 229, 255, 255), bg_color=(18, 22, 34, 250))
    create_9patch_panel("assets/ui/panels/card_panel_magenta.png", border_color=(224, 64, 251, 255), bg_color=(18, 22, 34, 250))
    create_9patch_panel("assets/ui/panels/card_panel_neutral.png", border_color=(34, 42, 62, 255), bg_color=(18, 22, 34, 250))
    create_9patch_panel("assets/ui/panels/pill_trophy.png", border_color=(255, 213, 79, 255), bg_color=(18, 22, 34, 255), size=(32, 16), border_width=1, radius=6)
    create_9patch_panel("assets/ui/panels/panel_header_dock.png", border_color=(34, 42, 62, 255), bg_color=(26, 32, 48, 240), size=(32, 32), border_width=1, radius=6)
    create_9patch_panel("assets/ui/panels/criteria_win_box.png", border_color=(0, 230, 118, 255), bg_color=(0, 230, 118, 40), size=(32, 32), border_width=2, radius=4)
    create_9patch_panel("assets/ui/panels/criteria_loss_box.png", border_color=(255, 23, 68, 255), bg_color=(255, 23, 68, 40), size=(32, 32), border_width=2, radius=4)

    # Buttons
    # Emerald Green (READY, LONG/BUY, LOCK CHARTS, PLAY AGAIN)
    create_arcade_button("assets/ui/buttons/button_green.png", 
                         top_color=(100, 255, 160, 255), 
                         face_color=(0, 230, 118, 255), 
                         shadow_color=(0, 140, 60, 255), 
                         border_color=(0, 60, 25, 255))
    create_arcade_button("assets/ui/buttons/button_green_pressed.png", 
                         top_color=(0, 200, 90, 255), 
                         face_color=(0, 180, 80, 255), 
                         shadow_color=(0, 120, 50, 255), 
                         border_color=(0, 60, 25, 255), 
                         pressed=True)

    # Crimson Red (SHORT/SELL)
    create_arcade_button("assets/ui/buttons/button_red.png", 
                         top_color=(255, 120, 140, 255), 
                         face_color=(255, 23, 68, 255), 
                         shadow_color=(160, 10, 40, 255), 
                         border_color=(80, 5, 20, 255))
    create_arcade_button("assets/ui/buttons/button_red_pressed.png", 
                         top_color=(220, 20, 60, 255), 
                         face_color=(200, 15, 50, 255), 
                         shadow_color=(140, 10, 35, 255), 
                         border_color=(80, 5, 20, 255), 
                         pressed=True)

    # Arcade Gold (DUEL, LOBBY)
    create_arcade_button("assets/ui/buttons/button_gold.png", 
                         top_color=(255, 240, 150, 255), 
                         face_color=(255, 213, 79, 255), 
                         shadow_color=(180, 130, 20, 255), 
                         border_color=(80, 55, 10, 255))
    create_arcade_button("assets/ui/buttons/button_gold_pressed.png", 
                         top_color=(230, 180, 50, 255), 
                         face_color=(210, 160, 40, 255), 
                         shadow_color=(150, 100, 15, 255), 
                         border_color=(80, 55, 10, 255), 
                         pressed=True)

    # Dark Neutral (VS AI, PRIVATE ROOM, RESET)
    create_arcade_button("assets/ui/buttons/button_neutral.png", 
                         top_color=(50, 62, 90, 255), 
                         face_color=(26, 32, 48, 255), 
                         shadow_color=(14, 18, 28, 255), 
                         border_color=(8, 10, 16, 255))
    create_arcade_button("assets/ui/buttons/button_neutral_pressed.png", 
                         top_color=(30, 38, 55, 255), 
                         face_color=(18, 22, 34, 255), 
                         shadow_color=(10, 12, 20, 255), 
                         border_color=(8, 10, 16, 255), 
                         pressed=True)

    # Interactive Handles
    create_anchor_handle("assets/ui/panels/anchor_handle.png")
    create_slider_thumb("assets/ui/panels/slider_thumb.png")

    print("Successfully generated all 9-patch panel, button, and handle textures!")
