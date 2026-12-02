"""Build an independent-frame desktop pet GIF from a 3×2 RGBA sprite sheet."""

import argparse
from io import BytesIO
from pathlib import Path
from tempfile import NamedTemporaryFile

from PIL import GifImagePlugin, Image, ImageOps


def indexed_frame(cell):
    # GIF has binary transparency. Reserve index zero before encoding each palette.
    opaque = cell.getchannel("A").point(lambda alpha: 255 if alpha >= 128 else 0)
    rgb = Image.new("RGB", cell.size, (20, 20, 20))
    rgb.paste(cell.convert("RGB"), mask=opaque)
    quantized = rgb.quantize(colors=255, method=Image.Quantize.MEDIANCUT)
    palette = [0, 0, 0] + quantized.getpalette()[:765]
    palette += [0] * (768 - len(palette))
    shifted = quantized.point([min(255, index + 1) for index in range(256)])
    shifted.putpalette(palette)
    shifted.paste(0, mask=ImageOps.invert(opaque))
    return shifted


def encode(sheet, delay_ms):
    if sheet.mode != "RGBA" or sheet.size != (1536, 1024):
        raise ValueError("Expected a 1536 × 1024 RGBA sheet with six 512 × 512 cells.")
    if not 20 <= delay_ms <= 2000 or delay_ms % 10:
        raise ValueError("Use a frame delay between 20 and 2000 ms in 10 ms steps.")

    stream = BytesIO()
    for index in range(6):
        left, top = index % 3 * 512, index // 3 * 512
        frame = indexed_frame(sheet.crop((left, top, left + 512, top + 512)))
        if index == 0:
            header, _ = GifImagePlugin.getheader(frame, info={"loop": 0, "transparency": 0})
            stream.writelines(header)
        # WPF displays each bitmap on its own. Write a complete image descriptor
        # per frame even if only the wand or paw changed between two pictures.
        blocks = GifImagePlugin.getdata(
            frame, duration=delay_ms, transparency=0, disposal=2,
            include_color_table=index > 0, optimize=False,
        )
        stream.writelines(blocks)
    stream.write(b";")
    stream.seek(0)
    with Image.open(stream) as check:
        if check.n_frames != 6 or check.info.get("loop") != 0:
            raise ValueError("Encoded GIF failed its frame-count or loop check.")
        for index in range(check.n_frames):
            check.seek(index)
            if check.tile[0][1] != (0, 0, 512, 512) or check.info["duration"] != delay_ms:
                raise ValueError(f"Invalid bounds or duration on frame {index + 1}.")
            check.load()
    return stream.getvalue()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sheet", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--delay-ms", type=int, default=140)
    args = parser.parse_args()
    if args.output.resolve() == args.sheet.resolve():
        parser.error("Choose a GIF output path distinct from the source sheet.")
    with Image.open(args.sheet) as sheet:
        data = encode(sheet, args.delay_ms)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with NamedTemporaryFile(dir=args.output.parent, delete=False) as pending:
        temporary = Path(pending.name)
    try:
        temporary.write_bytes(data)
        temporary.replace(args.output)
    finally:
        temporary.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
