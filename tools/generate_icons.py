from pathlib import Path

from PIL import Image, ImageDraw

NAVY = (11, 31, 58, 255)
GOLD = (201, 162, 39, 255)
CREAM = (247, 244, 238, 255)


def draw_mark(size: int) -> Image.Image:
    img = Image.new("RGBA", (size, size), NAVY)
    draw = ImageDraw.Draw(img)
    margin = size * 0.18
    draw.rounded_rectangle(
        [margin, margin, size - margin, size - margin],
        radius=size * 0.16,
        fill=(16, 42, 78, 255),
    )
    base = size * 0.70
    heights = [0.18, 0.28, 0.40]
    xs = [0.30, 0.45, 0.60]
    for x, height in zip(xs, heights):
        left = size * x
        top = base - size * height
        draw.rounded_rectangle(
            [left, top, left + size * 0.10, base],
            radius=size * 0.02,
            fill=GOLD,
        )
    points = [
        (size * 0.28, size * 0.58),
        (size * 0.42, size * 0.50),
        (size * 0.55, size * 0.42),
        (size * 0.72, size * 0.30),
    ]
    draw.line(points, fill=CREAM, width=max(2, size // 28))
    radius = max(2, size // 28)
    end = points[-1]
    draw.ellipse(
        [end[0] - radius, end[1] - radius, end[0] + radius, end[1] + radius],
        fill=CREAM,
    )
    return img


def main() -> None:
    root = Path(__file__).resolve().parents[1]
    assets = root / "assets" / "images"
    assets.mkdir(parents=True, exist_ok=True)
    draw_mark(1024).save(assets / "app_icon.png")

    android_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in android_sizes.items():
        out = root / "android" / "app" / "src" / "main" / "res" / folder / "ic_launcher.png"
        draw_mark(size).save(out)

    ios_dir = root / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    ios_files = {
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    for name, size in ios_files.items():
        draw_mark(size).save(ios_dir / name)

    print("icons written")


if __name__ == "__main__":
    main()
