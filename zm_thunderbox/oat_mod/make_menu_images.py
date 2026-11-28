"""Builds the main menu's Thunderbox images from the screenshots in menu_shots/, and their materials.

    menu_shots/aerial.png   straight down over the map, bunker in the middle -> the start location screen's map
                            (menu_zm_thunderbox_map, and _blur behind the lobby)
    menu_shots/oblique.png  an angled aerial of the playable area             -> the start location's highlight
                            (menu_zm_map_thunderbox_blit_default)
    menu_shots/lobby.png    a shot of the bunker                              -> the lobby's map picture
                            (menu_zm_thunderbox_zclassic_default, ..._zstandard_default)

A flat-coloured background (the editor's void, read from the top-left pixel) is treated as empty. Replace a shot
with an in-game screenshot of the same framing and run this again; build.py takes the results from images/ and
materials/.
"""
import json
import os
import struct
import subprocess

import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
SHOTS = os.path.join(HERE, "menu_shots")
DEV = os.environ.get("THUNDERBOX_DEV_RESOURCES", r"E:\CoD\Projects\T6\dev-resources")
IMAGE_CONVERTER = os.path.join(DEV, "oat-windows", "ImageConverter.exe")

# material -> the image it shows
MATERIALS = {
    "menu_zm_thunderbox_map": "menu_zm_map_thunderbox",
    "menu_zm_thunderbox_map_blur": "menu_zm_map_thunderbox_blur",
    "menu_zm_map_thunderbox_blit_default": "menu_zm_map_thunderbox_blit_default",
    "menu_zm_thunderbox_zclassic_default": "menu_zm_thunderbox_lobby",
    "menu_zm_thunderbox_zstandard_default": "menu_zm_thunderbox_lobby",
}


def load(name):
    image = np.asarray(Image.open(os.path.join(SHOTS, name)).convert("RGB")).astype(np.float32)
    empty = np.all(np.abs(image - image[0, 0]) <= 4, axis=2)
    if not empty.any() or empty.mean() > 0.95:
        empty[:] = False   # an in-game screenshot has no flat void
    return image, empty


def grade(rgb, keep_colour, gain, tint=(1.0, 1.0, 1.0)):
    """Takes most of the colour out (the editor draws untextured trees in loud colours) and darkens."""
    grey = rgb @ np.array([0.3, 0.59, 0.11], dtype=np.float32)
    out = rgb * keep_colour + grey[..., None] * (1 - keep_colour)
    return np.clip(out * gain * np.array(tint, dtype=np.float32), 0, 255)


def soft(mask, radius):
    image = Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(radius))
    return np.asarray(image).astype(np.float32) / 255


def make_map():
    rgb, empty = load("aerial.png")
    rgb = grade(rgb, 0.25, 0.62, (0.92, 0.95, 1.05))
    h, w = empty.shape
    # fade the map's edge into the dark round it, and darken towards the corners
    ground = soft(~empty, w / 40)[..., None]
    rgb = rgb * ground + np.array([14, 14, 16], dtype=np.float32) * (1 - ground)
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    x, y = x / (w - 1) * 2 - 1, y / (h - 1) * 2 - 1
    rgb *= np.clip(1.15 - 0.55 * (x * x + y * y), 0.25, 1)[..., None]
    sharp = Image.fromarray(rgb.astype(np.uint8)).resize((2048, 2048), Image.LANCZOS)
    blur = sharp.filter(ImageFilter.GaussianBlur(14))
    return np.asarray(sharp), np.asarray(blur)


def make_blit():
    rgb, empty = load("oblique.png")
    rgb = grade(rgb, 0.45, 0.95)
    alpha = soft(~empty, 6) * soft(~empty, 2)
    image = Image.fromarray(np.dstack([rgb, alpha * 255]).astype(np.uint8), "RGBA")
    # crop to what is there, centre it on a 2:1 canvas, then the game's 512x256
    box = image.getbbox()
    width, height = box[2] - box[0], box[3] - box[1]
    canvas_w = int(max(width, height * 2) * 1.08)
    canvas = Image.new("RGBA", (canvas_w, canvas_w // 2), (0, 0, 0, 0))
    canvas.paste(image.crop(box), ((canvas.width - width) // 2, (canvas.height - height) // 2))
    return np.asarray(canvas.resize((512, 256), Image.LANCZOS))


def make_lobby():
    rgb, _ = load("lobby.png")
    rgb = grade(rgb, 0.5, 0.9, (0.75, 0.82, 1.05))
    side = min(rgb.shape[:2])
    top, left = (rgb.shape[0] - side) // 2, (rgb.shape[1] - side) // 2
    image = Image.fromarray(rgb[top:top + side, left:left + side].astype(np.uint8)).resize((256, 256), Image.LANCZOS)
    y, x = np.mgrid[0:256, 0:256].astype(np.float32) / 255 * 2 - 1
    alpha = np.clip((1 - np.maximum(np.abs(x), np.abs(y))) / 0.12, 0, 1)   # soft edges, as the stock pictures have
    return np.dstack([np.asarray(image), alpha * 255]).astype(np.uint8)


# --- DXT1 / DXT5 compression -------------------------------------------------------------------------------------

def to565(c):
    c = np.clip(c, 0, 255)
    r = np.round(c[..., 0] * 31 / 255).astype(np.uint32)
    g = np.round(c[..., 1] * 63 / 255).astype(np.uint32)
    b = np.round(c[..., 2] * 31 / 255).astype(np.uint32)
    return (r << 11) | (g << 5) | b


def from565(v):
    return np.stack([(v >> 11 & 31) * 255 / 31, (v >> 5 & 63) * 255 / 63, (v & 31) * 255 / 31], axis=-1).astype(np.float32)


def blocks(pixels):
    """(h, w, c) -> (h/4, w/4, 16, c), each block's pixels in row order."""
    h, w, c = pixels.shape
    return pixels.reshape(h // 4, 4, w // 4, 4, c).transpose(0, 2, 1, 3, 4).reshape(h // 4, w // 4, 16, c).astype(np.float32)


def colour_blocks(rgb):
    lum = rgb @ np.array([0.3, 0.59, 0.11], dtype=np.float32)
    hi = np.take_along_axis(rgb, lum.argmax(axis=2)[..., None, None], axis=2)[:, :, 0]
    lo = np.take_along_axis(rgb, lum.argmin(axis=2)[..., None, None], axis=2)[:, :, 0]
    c0, c1 = to565(hi), to565(lo)
    swap = c0 < c1
    c0, c1 = np.where(swap, c1, c0), np.where(swap, c0, c1)   # c0 > c1: the four-colour mode
    a, b = from565(c0), from565(c1)
    axis = a - b
    length = np.maximum((axis * axis).sum(-1), 1)
    t = ((rgb - b[:, :, None]) * axis[:, :, None]).sum(-1) / length[..., None]
    code = np.where(t > 5 / 6, 0, np.where(t > 0.5, 2, np.where(t > 1 / 6, 3, 1))).astype(np.uint32)
    code = np.where((c0 == c1)[..., None], 0, code)
    bits = (code << (2 * np.arange(16, dtype=np.uint32))).sum(-1, dtype=np.uint64).astype(np.uint32)
    out = np.zeros(c0.shape + (8,), np.uint8)
    out[..., 0:2] = c0.astype("<u2")[..., None].view(np.uint8)
    out[..., 2:4] = c1.astype("<u2")[..., None].view(np.uint8)
    out[..., 4:8] = bits.astype("<u4")[..., None].view(np.uint8)
    return out


def alpha_blocks(alpha):
    a0, a1 = alpha.max(axis=2), alpha.min(axis=2)   # a0 > a1: the eight-alpha mode
    span = np.maximum(a0 - a1, 1)
    level = np.round((a0[..., None] - alpha) / span[..., None] * 7).astype(np.uint64)   # 0 = a0 ... 7 = a1
    code = np.where(level == 0, 0, np.where(level == 7, 1, level + 1)).astype(np.uint64)
    code = np.where((a0 == a1)[..., None], 0, code)
    bits = (code << (np.uint64(3) * np.arange(16, dtype=np.uint64))).sum(-1, dtype=np.uint64)
    out = np.zeros(a0.shape + (8,), np.uint8)
    out[..., 0] = a0.astype(np.uint8)
    out[..., 1] = a1.astype(np.uint8)
    out[..., 2:8] = bits.astype("<u8")[..., None].view(np.uint8)[..., :6]
    return out


def write_dds(path, pixels):
    h, w = pixels.shape[:2]
    data = colour_blocks(blocks(pixels[..., :3]))
    fourcc = b"DXT1"
    if pixels.shape[2] == 4:
        data = np.concatenate([alpha_blocks(blocks(pixels[..., 3:4])[..., 0]), data], axis=-1)
        fourcc = b"DXT5"
    header = struct.pack("<4s7I44x2I4s20xI16x", b"DDS ", 124, 0x81007, h, w, data.size, 0, 1, 32, 4, fourcc, 0x1000)
    assert len(header) == 128
    with open(path, "wb") as handle:
        handle.write(header + data.tobytes())


def main():
    work = os.path.join(SHOTS, "_out")
    os.makedirs(work, exist_ok=True)
    os.makedirs(os.path.join(HERE, "images"), exist_ok=True)

    sharp, blur = make_map()
    images = {
        "menu_zm_map_thunderbox": sharp,
        "menu_zm_map_thunderbox_blur": blur,
        "menu_zm_map_thunderbox_blit_default": make_blit(),
        "menu_zm_thunderbox_lobby": make_lobby(),
    }
    for name, pixels in images.items():
        dds = os.path.join(work, name + ".dds")
        write_dds(dds, pixels)
        Image.fromarray(pixels).save(os.path.join(work, name + ".png"))   # a copy to look at
        subprocess.run([IMAGE_CONVERTER, "--t6", dds], cwd=work, check=True, stdout=subprocess.DEVNULL)
        os.replace(os.path.join(work, name + ".iwi"), os.path.join(HERE, "images", name + ".iwi"))
        print(f"images/{name}.iwi  {pixels.shape[1]}x{pixels.shape[0]}")

    with open(os.path.join(SHOTS, "material_template.json"), encoding="utf-8") as handle:
        template = json.load(handle)
    for material, image in MATERIALS.items():
        template["textures"][0]["image"] = image
        with open(os.path.join(HERE, "materials", material + ".json"), "w", encoding="utf-8", newline="\n") as handle:
            json.dump(template, handle, indent=4)
            handle.write("\n")
        print(f"materials/{material}.json -> {image}")


if __name__ == "__main__":
    main()
