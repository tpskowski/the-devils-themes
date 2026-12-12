"""Encode Shinra's hand-drawn pixel maps with Pillow. Run from the repo root."""
from pathlib import Path

from PIL import Image, ImageColor

palette = {
    "#": "#05051b", "s": "#44466c", "g": "#878ba5", "l": "#c4ccdf",
    "w": "#ffffff", "b": "#2444dc", "c": "#38c8e8", "a": "#7cf4ff",
    "y": "#f0e442", "r": "#e83838",
}


def sprite(name, rows, scale=1):
    grid = rows.strip().splitlines()
    image = Image.new("RGBA", (max(map(len, grid)), len(grid)))
    for y, row in enumerate(grid):
        for x, pixel in enumerate(row):
            if pixel != ".":
                image.putpixel((x, y), ImageColor.getrgb(palette[pixel]))
    if scale > 1:
        image = image.resize((image.width * scale, image.height * scale),
                             Image.Resampling.NEAREST)
    image.save(Path("themes/shinra/art") / (name + ".png"))


sprite("hand", """
......######..........
....##wwwwww#########.
...#lwwwwwwwwwwwwwwwl#
.##wwwwllwwwwwwwwwwlg#
#wl#wwwwwllgg########.
#wlg#wwwwwl#wwlg#.....
#wlgs#lwwlg#llgs#.....
#wlgs#llllg#wwlg#.....
#algs#lgllg#llgs#.....
#clgs#lgggg#wwl#......
#bgs#ggssssglgg#......
.###sssggggsss#.......
....##########........
......................
""", 2)

sprite("blocked", """
....####....
..##wwww##..
.#wwrrrrww#.
.#wrr..rrw#.
#wr.rr...rw#
#wr..rr..rw#
#wr...rr.rw#
#wr....rrrw#
.#wr....rw#.
.#wwrrrrww#.
..##wwww##..
....####....
""", 2)

sprite("menu", """
.##############.
#wwwwwwwwwwwwwl#
#gggggggggggggs#
.##############.
................
.##############.
#waaaaaaaaaaaac#
#cccccccccccccb#
.##############.
................
.##############.
#wwwwwwwwwwwwwl#
#gggggggggggggs#
.##############.
""")

sprite("book", """
..####....####..
.#wwww#..#wwww#.
#lawwww##wwwwal#
#cwlwwwggwwwlwc#
#cwlglwggwlglwc#
#cwwwwwggwwwwwc#
#cwlglwggwlglwc#
#cwwwwwggwwwwwc#
#cwlwwwggwwwlwc#
#cwwwwwggwwwwwc#
#alggglgglgggla#
#cbbbbgllgbbbbc#
.######yy######.
.......##.......
""")

sprite("save", """
.#############..
#awwllllllwwww#.
#cwglgggglwlllc#
#cwglgggglwlllc#
#cwgllllllwlllc#
#cwwwwwwwwwwwwc#
#caaaaaaaaaaaac#
#ccbbbbbbbbbbcc#
#cb##########bc#
#cb#wwwwwwww#bc#
#cb#lggggggl#bc#
#cb#wwwwwwww#bc#
#cb#lggggggl#bc#
#cb#wwwwwwww#bc#
#bb#llllllll#bb#
.##############.
""")

sprite("add", """
.....####.....
....#wwwl#....
....#waac#....
....#waac#....
.####waac####.
#wwwwwaawwwwl#
#waaaaaaaaaac#
#waaaaaaaaaac#
#lccccaaccccb#
.####waac####.
....#waac#....
....#waac#....
....#lccb#....
.....####.....
""")

sprite("search", """
...######.......
..#wwwwwl#......
.#wlaaaawc#.....
#wlawcbbawc#....
#waac...bac#....
#wac.....ac#....
#wal.....ac#....
#walb...bac#....
#glwabbbacs#....
.#gcaaaacsg#....
..#gcccss#wl#...
...######glwl#..
..........#lwl#.
...........#lwl#
............#lg#
.............##.
""")
