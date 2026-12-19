"""Tối ưu ảnh PNG/JPEG cho web, giữ nguyên tên file (không phải đổi đường dẫn trong database).

Với mỗi ảnh trong thư mục:
  1. (tùy chọn --resize) Thu nhỏ ảnh gốc nếu cạnh dài vượt --max px, lưu lại đúng định dạng cũ.
  2. Tạo bản WebP bên cạnh: anh.png -> anh.png.webp. Nginx trả bản này cho trình duyệt hỗ trợ WebP.
     Bỏ qua nếu bản WebP đã mới hơn ảnh gốc, hoặc không nhỏ hơn ảnh gốc.

Chạy lại nhiều lần an toàn (chỉ xử lý ảnh mới hoặc vừa đổi).
Cần Pillow:  pip install pillow
Ví dụ:  python optimize_images.py data/uploads --resize
"""

import argparse
import os
import sys

from PIL import Image, ImageOps

EXTS = (".png", ".jpg", ".jpeg")


def has_alpha(im: Image.Image) -> bool:
    return im.mode in ("RGBA", "LA") or (im.mode == "P" and "transparency" in im.info)


def save_like_original(im: Image.Image, path: str, ext: str) -> None:
    tmp = path + ".tmp"
    if ext == ".png":
        im.save(tmp, format="PNG", optimize=True)
    else:
        im.convert("RGB").save(tmp, format="JPEG", quality=85, optimize=True, progressive=True)
    os.replace(tmp, path)


def process(path: str, max_side: int, resize: bool, quality: int, stats: dict) -> None:
    ext = os.path.splitext(path)[1].lower()
    before = os.path.getsize(path)
    try:
        with Image.open(path) as opened:
            im = ImageOps.exif_transpose(opened)
            im.load()
    except Exception as exc:  # ảnh hỏng hoặc định dạng lạ: bỏ qua, không dừng cả lô
        print(f"  BỎ QUA {path}: {exc}", file=sys.stderr)
        return

    if im.mode == "CMYK":
        im = im.convert("RGB")
    elif im.mode not in ("RGB", "RGBA", "L", "LA", "P"):
        im = im.convert("RGBA" if has_alpha(im) else "RGB")

    if max(im.size) > max_side:
        im.thumbnail((max_side, max_side), Image.LANCZOS)
        if resize:
            save_like_original(im, path, ext)
            after = os.path.getsize(path)
            if after < before:
                stats["resized"] += 1
                stats["saved_original"] += before - after
            before = after

    webp = path + ".webp"
    if os.path.exists(webp) and os.path.getmtime(webp) >= os.path.getmtime(path):
        return
    src = im.convert("RGBA" if has_alpha(im) else "RGB")
    tmp = webp + ".tmp"
    src.save(tmp, format="WEBP", quality=quality, method=4)
    if os.path.getsize(tmp) < before * 0.9:
        os.replace(tmp, webp)
        stats["webp"] += 1
        stats["webp_bytes"] += os.path.getsize(webp)
        stats["webp_source_bytes"] += before
    else:
        os.remove(tmp)
        if os.path.exists(webp):
            os.remove(webp)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("dirs", nargs="+", help="Thư mục chứa ảnh (quét cả thư mục con)")
    parser.add_argument("--max", type=int, default=1920, help="Cạnh dài tối đa, px (mặc định 1920)")
    parser.add_argument("--resize", action="store_true", help="Thu nhỏ luôn ảnh gốc nếu lớn hơn --max")
    parser.add_argument("--quality", type=int, default=82, help="Chất lượng WebP 1-100 (mặc định 82)")
    args = parser.parse_args()

    stats = dict(resized=0, saved_original=0, webp=0, webp_bytes=0, webp_source_bytes=0)
    for root_dir in args.dirs:
        for dirpath, _, files in os.walk(root_dir):
            for name in files:
                if name.lower().endswith(EXTS):
                    process(os.path.join(dirpath, name), args.max, args.resize, args.quality, stats)

    mb = 1024 * 1024
    print(f"Ảnh gốc đã thu nhỏ: {stats['resized']} (giảm {stats['saved_original'] / mb:.1f} MB)")
    print(
        f"Bản WebP mới: {stats['webp']} "
        f"({stats['webp_source_bytes'] / mb:.1f} MB -> {stats['webp_bytes'] / mb:.1f} MB)"
    )


if __name__ == "__main__":
    main()
