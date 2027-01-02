#!/usr/bin/env python3
"""Pack the textures bake.js drew from the owner's Ultra file into the game (godot/art/stage1, 1.82.0).

    node tools/stage1_ultra/bake.js build/stage1_ultra/png
    python3 tools/stage1_ultra/pack.py build/stage1_ultra/png godot/art/stage1
    godot --headless --path godot --import

Colour pictures (container sides, doors and roofs, the snowy and the wet ground, concrete, the glows, the moon, the 07) are
kept as lossless WebP and go into the game's package as lossy WebP (quality 0.9, with mipmaps): small to download and
the same on every renderer. The grey bump and roughness maps are kept as 8-bit grey PNG and go in lossless: the bump
maps as pictures the game reads itself (Godot's "Image" importer), turned into normal maps when the stage is built
(YardUltra.normal; read back from a texture, a grey picture loses its numbers on the web renderer), the roughness maps
as textures, read as they are.
The wet asphalt went in with 1.83.0 (B-70: 1-1 the file's blue dawn and 1-2 its night after the rain, both on it); before
that only the snowy ground was packed, stage 1 being the file's snowy night.
The containers' pictures are left out since 1.107.0 (C-ㅁ-11, the owner's "컨테이너 박스가 너무 새것같고 반짝거리고 채도가 너무 높아.
고쳐"): the file paints them new. The game's are worn.py's, beside this file. The crates' too (C-ㅁ-13): theirs are
worn_yard.py's. And the 07 on the ground (1.121.0, C-ㅁ-15: it is stage 1, so the number is 01, and worn): worn_lines.py's.
With SKIP empty the file's are packed again.
"""
import os
import sys

from PIL import Image

GREY = {
    "side_bump_long", "side_bump_short", "side_rough_long", "side_rough_short", "door_bump", "door_rough", "roof_bump",
    "snow_bump", "snow_rough", "concrete_bump", "crate_bump", "asphalt_bump", "asphalt_rough",
}
ROUGH = {"side_rough_long", "side_rough_short", "door_rough", "snow_rough", "asphalt_rough"}   # (read as textures, with mipmaps; the rest are bump maps)
SKIP = ("side_", "door_", "roof_", "crate_", "stencil_")   # (the containers', the crates' and the number's, by how their names begin)

COLOUR_IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=1
compress/lossy_quality=0.9
mipmaps/generate=true
detect_3d/compress_to=0
"""
GREY_IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=0
mipmaps/generate=true
detect_3d/compress_to=0
"""
BUMP_IMPORT = """[remap]

importer="image"
type="Image"

[params]

"""


def main() -> None:
    src, dst = sys.argv[1], sys.argv[2]
    os.makedirs(dst, exist_ok=True)
    total = 0
    for f in sorted(os.listdir(src)):
        if not f.endswith(".png"):
            continue
        name = f[:-4]
        if name.startswith(SKIP):
            continue
        im = Image.open(os.path.join(src, f))
        if name in GREY:
            r, g, b, _a = im.convert("RGBA").split()
            if r.tobytes() != g.tobytes() or r.tobytes() != b.tobytes():
                sys.exit("%s is not grey" % name)
            out = os.path.join(dst, name + ".png")
            r.save(out, optimize=True)
            imp = GREY_IMPORT if name in ROUGH else BUMP_IMPORT
        else:
            keep_alpha = im.mode == "RGBA" and im.getextrema()[3][0] < 255
            im = im.convert("RGBA" if keep_alpha else "RGB")
            out = os.path.join(dst, name + ".webp")
            im.save(out, lossless=True, quality=100, method=6)
            imp = COLOUR_IMPORT
        # (an .import already there keeps its uid and the rest Godot wrote into it)
        if not os.path.exists(out + ".import"):
            with open(out + ".import", "w") as fh:
                fh.write(imp)
        total += os.path.getsize(out)
        print("%-20s %9d" % (os.path.basename(out), os.path.getsize(out)))
    print("total %.2f MB" % (total / 1e6))


if __name__ == "__main__":
    main()
