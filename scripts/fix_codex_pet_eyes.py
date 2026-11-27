#!/usr/bin/env python3
"""Fix 16-direction eye-tracking orientation when importing a Codex pet into Antigravity Pet.

Codex pets use an 8x11 spritesheet (1536x2288, 192x208 per cell) whose look-direction
frames (rows 9 and 10, 16 cells total) start at 12 o'clock (North) going clockwise:
  index 0 = UP, 4 = RIGHT, 8 = DOWN, 12 = LEFT.

Antigravity Pet expects look-direction frames starting at 3 o'clock (East) going clockwise:
  index 0 = RIGHT, 4 = DOWN, 8 = LEFT, 12 = UP.

Shifting the 16 cells by +4 (new[i] = old[(i + 4) % 16]) aligns all 16 gaze directions
with the mouse cursor. Also supports converting .webp -> .png and exporting a preview PNG.
"""

import argparse
import json
import sys
import zipfile
from pathlib import Path

try:
    from PIL import Image
except ImportError:
    print("Error: Pillow is required. Install with: pip install Pillow", file=sys.stderr)
    sys.exit(1)

COLS = 8
ROWS = 11
LOOK_ROWS = (9, 10)
DEFAULT_SHIFT = 4  # Codex (12 o'clock = 0) -> Antigravity Pet (3 o'clock = 0)


def shift_look_rows(img: Image.Image, shift: int = DEFAULT_SHIFT) -> Image.Image:
    w, h = img.size
    if w % COLS != 0 or h % ROWS != 0:
        raise ValueError(f"Spritesheet size {w}x{h} is not evenly divisible by {COLS}x{ROWS}.")

    cell_w = w // COLS
    cell_h = h // ROWS

    out = img.convert("RGBA").copy()
    look_cells = []
    for row in LOOK_ROWS:
        for col in range(COLS):
            box = (col * cell_w, row * cell_h, (col + 1) * cell_w, (row + 1) * cell_h)
            look_cells.append(out.crop(box))

    total = len(look_cells)
    for i in range(total):
        src = look_cells[(i + shift) % total]
        row = LOOK_ROWS[i // COLS]
        col = i % COLS
        out.paste(src, (col * cell_w, row * cell_h))

    return out


def extract_preview(img: Image.Image, row: int = 0, col: int = 0) -> Image.Image:
    w, h = img.size
    cell_w = w // COLS
    cell_h = h // ROWS
    box = (col * cell_w, row * cell_h, (col + 1) * cell_w, (row + 1) * cell_h)
    return img.convert("RGBA").crop(box)


def package_zip(pet_dir: Path, zip_path: Path, pet_id: str) -> None:
    zip_path.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for file_path in sorted(pet_dir.rglob("*")):
            if not file_path.is_file():
                continue
            if file_path.name.startswith(".") or file_path.suffix == ".bak":
                continue
            rel = file_path.relative_to(pet_dir)
            zf.write(file_path, arcname=str(Path(pet_id) / rel))


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Align Codex pet 16-direction eye tracking for Antigravity Pet."
    )
    parser.add_argument("input", type=Path, help="Input spritesheet (.png or .webp)")
    parser.add_argument("output", type=Path, help="Output spritesheet (.png)")
    parser.add_argument(
        "--shift",
        type=int,
        default=DEFAULT_SHIFT,
        help="Clockwise slot shift across the 16 look frames (default: 4).",
    )
    parser.add_argument(
        "--backup",
        type=Path,
        default=None,
        help="Optional backup path to copy the original input before overwriting.",
    )
    parser.add_argument(
        "--preview",
        type=Path,
        default=None,
        help="Optional path to save a full-body preview PNG (row 0, col 0).",
    )
    parser.add_argument(
        "--pet-dir",
        type=Path,
        default=None,
        help="Optional pet folder containing pet.json to zip into --zip-out.",
    )
    parser.add_argument(
        "--zip-out",
        type=Path,
        default=None,
        help="Optional output .zip path for 1-click Antigravity Pet import.",
    )
    args = parser.parse_args()

    if args.backup:
        import shutil
        args.backup.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(args.input, args.backup)
        print(f"Backed up original spritesheet: {args.backup}")

    img = Image.open(args.input)
    fixed = shift_look_rows(img, shift=args.shift)

    args.output.parent.mkdir(parents=True, exist_ok=True)
    fixed.save(args.output, format="PNG")
    print(f"Saved aligned spritesheet ({fixed.size[0]}x{fixed.size[1]}): {args.output}")

    if args.preview:
        prev = extract_preview(fixed, row=0, col=0)
        args.preview.parent.mkdir(parents=True, exist_ok=True)
        prev.save(args.preview, format="PNG")
        print(f"Saved preview image ({prev.size[0]}x{prev.size[1]}): {args.preview}")

    if args.pet_dir and args.zip_out:
        manifest_path = args.pet_dir / "pet.json"
        pet_id = args.pet_dir.name
        if manifest_path.exists():
            meta = json.loads(manifest_path.read_text(encoding="utf-8"))
            pet_id = meta.get("id") or pet_id
        package_zip(args.pet_dir, args.zip_out, pet_id)
        print(f"Created importable pet pack zip: {args.zip_out}")


if __name__ == "__main__":
    main()
