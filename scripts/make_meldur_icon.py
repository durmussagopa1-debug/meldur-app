import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

def main():
    src = Path(sys.argv[1]) if len(sys.argv) > 1 else None
    out_dir = Path('android/app/src/main/res')

    if src and src.exists():
        im = Image.open(src).convert('RGBA')
        w, h = im.size
        side = int(min(w, h) * 0.70)
        cy = int(h * 0.42)
        left = max(0, (w - side) // 2)
        top = max(0, cy - side // 2)
        square = im.crop((left, top, left + side, top + side)).resize((1024, 1024), Image.Resampling.LANCZOS)
    else:
        # Fallback: Dark anthracite + gold Meldur monogram
        size = 1024
        square = Image.new('RGBA', (size, size), (14, 15, 18, 255))
        draw = ImageDraw.Draw(square)
        gold = (212, 175, 55, 255)
        draw.ellipse((72, 72, size - 72, size - 72), outline=gold, width=14)
        # Crown
        crown = [(410, 290), (455, 205), (512, 265), (569, 205), (614, 290)]
        draw.polygon(crown, fill=gold)
        # Bold M
        m_pts = [
            (250, 760), (250, 340), (350, 340),
            (512, 560), (674, 340), (774, 340),
            (774, 760), (674, 760), (674, 515),
            (512, 710), (350, 515), (350, 760)
        ]
        draw.polygon(m_pts, fill=gold)
        square = square.filter(ImageFilter.GaussianBlur(0.3))

    Path('assets/meldur_icon.png').write_bytes(b'') if False else None
    square.save('assets/meldur_icon.png')

    sizes = {
        'mipmap-mdpi': 48,
        'mipmap-hdpi': 72,
        'mipmap-xhdpi': 96,
        'mipmap-xxhdpi': 144,
        'mipmap-xxxhdpi': 192,
    }
    for folder, px in sizes.items():
        target = out_dir / folder / 'ic_launcher.png'
        target.parent.mkdir(parents=True, exist_ok=True)
        square.resize((px, px), Image.Resampling.LANCZOS).save(target)

    # Adaptive icon foreground & background (Android 13+)
    fg = square.resize((432, 432), Image.Resampling.LANCZOS)
    canvas = Image.new('RGBA', (1080, 1080), (0, 0, 0, 0))
    canvas.paste(fg, ((1080 - 432) // 2, (1080 - 432) // 2), fg)
    for folder in sizes:
        canvas.resize((432, 432), Image.Resampling.LANCZOS).save(out_dir / folder / 'ic_launcher_foreground.png')

    bg = Image.new('RGBA', (1080, 1080), (14, 15, 18, 255))
    for folder in sizes:
        bg.resize((432, 432), Image.Resampling.LANCZOS).save(out_dir / folder / 'ic_launcher_background.png')

    anydpi = out_dir / 'mipmap-anydpi-v26'
    anydpi.mkdir(parents=True, exist_ok=True)
    xml = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
'''
    (anydpi / 'ic_launcher.xml').write_text(xml, encoding='utf-8')
    print('Generated Meldur AI launcher icons successfully')

if __name__ == '__main__':
    main()
