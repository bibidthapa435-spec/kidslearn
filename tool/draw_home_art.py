"""Draws the Home pictures that are not in the mockup, in the same soft style.

python tool/draw_home_art.py (needs Pillow, and Chrome or Edge to draw SVG).
"""
import math
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

BROWSERS = [
    r"C:\Program Files\Google\Chrome\Application\chrome.exe",
    r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
]


def ball_fill(name, light, main, dark):
    return (
        f'<radialGradient id="{name}" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="{light}"/>'
        f'<stop offset=".5" stop-color="{main}"/><stop offset="1" stop-color="{dark}"/></radialGradient>'
    )


def down(name, top, foot):
    return (
        f'<linearGradient id="{name}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/>'
        f'<stop offset="1" stop-color="{foot}"/></linearGradient>'
    )


DEFS = (
    ball_fill("red", "#ff9a86", "#f4402f", "#c11d1d")
    + ball_fill("yellow", "#fff3a0", "#ffc928", "#f09a00")
    + ball_fill("green", "#c9f08a", "#62bd2c", "#3a8f1a")
    + ball_fill("blue", "#9fd6ff", "#2b8df5", "#1259c4")
    + ball_fill("orange", "#ffd08a", "#ff8f1f", "#e06400")
    + ball_fill("purple", "#dcb8ff", "#9a55ee", "#6a2fc0")
    + '<filter id="soft" x="-20%" y="-20%" width="140%" height="140%">'
    '<feDropShadow dx="0" dy="4" stdDeviation="3" flood-color="#0b2240" flood-opacity=".28"/></filter>'
)


def ball(x, y, r, fill):
    return (
        f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#{fill})"/>'
        f'<ellipse cx="{x - r * .34}" cy="{y - r * .46}" rx="{r * .27}" ry="{r * .17}" '
        f'transform="rotate(-32 {x - r * .34} {y - r * .46})" fill="#fff" opacity=".75"/>'
    )


def star(x, y, r, fill, edge):
    points = " ".join(
        f"{x + math.sin(i * math.pi / 5) * r * (.56 if i % 2 else 1):.1f},"
        f"{y - math.cos(i * math.pi / 5) * r * (.56 if i % 2 else 1):.1f}"
        for i in range(10)
    )
    return (
        f'<polygon points="{points}" fill="url(#{fill})" stroke="{edge}" stroke-width="7" stroke-linejoin="round"/>'
        f'<polygon points="{points}" fill="url(#{fill})"/>'
        f'<ellipse cx="{x - r * .2}" cy="{y - r * .3}" rx="{r * .16}" ry="{r * .1}" '
        f'transform="rotate(-35 {x - r * .2} {y - r * .3})" fill="#fff" opacity=".8"/>'
    )


def flower(x, y, colour):
    petals = "".join(
        f'<circle cx="{x + 7 * math.cos(i * 1.2566):.1f}" cy="{y + 7 * math.sin(i * 1.2566):.1f}" r="5.5" fill="{colour}"/>'
        for i in range(5)
    )
    return petals + f'<circle cx="{x}" cy="{y}" r="4.5" fill="#ffc928"/>'


def garden():
    return (
        down("wall", "#fffaf0", "#f5dfb8")
        + down("roof", "#ff7a5c", "#d92d20")
        + down("grass", "#b6e96a", "#5fae2a")
        + down("door", "#c98243", "#8f5222")
        + down("glass", "#c8efff", "#5fb9ef")
        + down("trunk", "#b57a45", "#7d4a20")
        + '<g filter="url(#soft)">'
        '<ellipse cx="128" cy="212" rx="120" ry="30" fill="url(#grass)"/>'
        '<rect x="196" y="140" width="16" height="66" rx="6" fill="url(#trunk)"/>'
        + ball(204, 112, 40, "green")
        + ball(184, 136, 24, "green")
        + ball(226, 138, 22, "green")
        + '<rect x="122" y="48" width="22" height="44" rx="4" fill="#c25a3a"/>'
        '<path d="M44 118 H156 V204 Q156 210 150 210 H50 Q44 210 44 204Z" fill="url(#wall)"/>'
        '<path d="M93 40 Q100 34 107 40 L176 104 Q184 116 170 118 H30 Q16 116 24 104Z" fill="url(#roof)"/>'
        '<path d="M96 46 L34 104" stroke="#ffb8a5" stroke-width="6" stroke-linecap="round" opacity=".7"/>'
        '<path d="M84 210 V164 Q84 146 100 146 Q116 146 116 164 V210Z" fill="url(#door)"/>'
        '<circle cx="109" cy="182" r="3.5" fill="#ffd34d"/>'
        + "".join(
            f'<rect x="{x}" y="138" width="24" height="26" rx="5" fill="url(#glass)" stroke="#fff" stroke-width="4"/>'
            f'<path d="M{x + 12} 138 V164 M{x} 151 H{x + 24}" stroke="#fff" stroke-width="3"/>'
            for x in (52, 124)
        )
        + "".join(f'<path d="M{x} 212 V226" stroke="#3f8f1f" stroke-width="4"/>' for x in (34, 62, 148, 178))
        + flower(34, 206, "#ff6fae")
        + flower(62, 212, "#fff")
        + flower(148, 212, "#ff6fae")
        + flower(178, 206, "#fff")
        + "</g>"
    )


def balloon(x, y, fill, knot):
    return (
        f'<path d="M{x} {y + 52} Q{x - 12} {y + 84} {x + 4} {y + 130}" stroke="#fff" stroke-width="4" fill="none"/>'
        f'<path d="M{x - 9} {y + 58} L{x} {y + 46} L{x + 9} {y + 58}Z" fill="{knot}" stroke="{knot}" stroke-width="4" stroke-linejoin="round"/>'
        f'<ellipse cx="{x}" cy="{y}" rx="42" ry="51" fill="url(#{fill})"/>'
        f'<ellipse cx="{x - 16}" cy="{y - 24}" rx="9" ry="14" transform="rotate(25 {x - 16} {y - 24})" fill="#fff" opacity=".75"/>'
    )


def games():
    pips = lambda spots, colour: "".join(f'<circle cx="{x}" cy="{y}" r="8" fill="{colour}"/>' for x, y in spots)
    return (
        down("top", "#ffffff", "#f1f5fb")
        + down("left", "#eef3fa", "#cfdbea")
        + down("right", "#dbe5f1", "#aebfd4")
        + '<g filter="url(#soft)">'
        + balloon(70, 66, "blue", "#1259c4")
        + balloon(186, 62, "yellow", "#f09a00")
        + '<g stroke-linejoin="round" stroke-width="10">'
        '<path d="M128 112 L192 142 L128 174 L64 142Z" fill="url(#top)" stroke="#fff"/>'
        '<path d="M64 148 L125 180 V242 L64 210Z" fill="url(#left)" stroke="#e6edf6"/>'
        '<path d="M192 148 L131 180 V242 L192 210Z" fill="url(#right)" stroke="#c6d3e4"/></g>'
        '<ellipse cx="128" cy="143" rx="15" ry="9" fill="#f4402f"/>'
        + pips([(80, 180), (94, 196), (109, 213)], "#2b8df5")
        + pips([(147, 190), (176, 176), (147, 219), (176, 204)], "#62bd2c")
        + "</g>"
    )


def sorting():
    weave = "".join(
        f'<rect x="{40 + c * 22 + (r % 2) * 11}" y="{146 + r * 19}" width="19" height="15" rx="6" fill="#ffd992" opacity=".55"/>'
        for r in range(4)
        for c in range(9)
    )
    return (
        down("basket", "#f3b157", "#b8702a")
        + down("rim", "#ffd086", "#cf8432")
        + '<clipPath id="body"><path d="M34 136 H222 L204 222 Q201 234 188 234 H68 Q55 234 52 222Z"/></clipPath>'
        '<g filter="url(#soft)">'
        '<path d="M52 128 Q128 -44 204 128" fill="none" stroke="#b8702a" stroke-width="17"/>'
        '<path d="M52 126 Q128 -46 204 126" fill="none" stroke="#f6bd6a" stroke-width="8"/>'
        + ball(128, 84, 30, "green")
        + ball(78, 106, 33, "red")
        + ball(178, 106, 33, "blue")
        + ball(128, 116, 33, "yellow")
        + '<g clip-path="url(#body)"><rect width="256" height="256" fill="url(#basket)"/>' + weave + "</g>"
        '<rect x="22" y="122" width="212" height="26" rx="13" fill="url(#rim)"/>'
        '<rect x="34" y="127" width="188" height="6" rx="3" fill="#fff" opacity=".45"/></g>'
    )


def sock(move):
    shape = "M70 22 H126 V134 Q126 148 138 156 L170 178 Q190 194 178 214 Q164 236 138 226 L86 198 Q70 188 70 168Z"
    clip = f"c{abs(hash(move)) % 999}"
    return (
        f'<g transform="{move}" filter="url(#soft)"><clipPath id="{clip}"><path d="{shape}"/></clipPath>'
        f'<path d="{shape}" fill="url(#wool)"/><g clip-path="url(#{clip})">'
        '<rect x="60" y="66" width="80" height="17" fill="#ffc928"/><rect x="60" y="98" width="80" height="17" fill="#ff7d1f"/>'
        '<circle cx="74" cy="190" r="32" fill="#ffc928"/><circle cx="176" cy="210" r="32" fill="#ff7d1f"/>'
        '<path d="M80 50 V176" stroke="#fff" stroke-width="9" opacity=".35" stroke-linecap="round"/></g>'
        '<rect x="62" y="14" width="72" height="30" rx="12" fill="#fff"/>'
        '<path d="M80 20 V38 M98 20 V38 M116 20 V38" stroke="#cfe0f2" stroke-width="5" stroke-linecap="round"/></g>'
    )


def matching():
    return down("wool", "#6cc4ff", "#1f78e6") + sock("translate(-58 8) scale(.94)") + sock("translate(56 16) scale(.94)")


def patterns():
    out = ""
    for row, y in enumerate((84, 172)):
        for col, x in enumerate((46, 128, 210)):
            out += ball(x, y, 36, "red") if (row + col) % 2 == 0 else star(x, y, 39, "yellow", "#ffc928")
    return f'<g filter="url(#soft)">{out}</g>'


def puzzles():
    pieces = [  # Its corner, its colours, and where its knob is.
        (34, 34, "#ff8a75", "#e5382b", (128, 81)),
        (128, 34, "#ffe06a", "#f5a800", (175, 128)),
        (128, 128, "#a5e05c", "#4ea823", (128, 175)),
        (34, 128, "#d3a6ff", "#8440dd", (81, 128)),
    ]
    fills = "".join(
        f'<linearGradient id="p{i}" gradientUnits="userSpaceOnUse" x1="{x}" y1="{y}" x2="{x + 94}" y2="{y + 94}">'
        f'<stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'
        for i, (x, y, a, b, _) in enumerate(pieces)
    )
    squares = "".join(
        f'<rect x="{x}" y="{y}" width="94" height="94" rx="10" fill="url(#p{i})"/>'
        f'<path d="M{x + 14} {y + 9} H{x + (62 if i < 2 else 26)}" stroke="#fff" stroke-width="7" stroke-linecap="round" opacity=".5"/>'
        for i, (x, y, *_) in enumerate(pieces)
    )
    # Each knob reaches into the next piece, all the way round.
    reach = [(11, 0), (0, 11), (-11, 0), (0, -11)]
    knobs = "".join(
        f'<circle cx="{k[0] + dx}" cy="{k[1] + dy}" r="18.5" fill="#0b2240" opacity=".16"/>'
        f'<circle cx="{k[0] + dx}" cy="{k[1] + dy}" r="16.5" fill="url(#p{i})"/>'
        f'<rect x="{k[0] - 10 - (4 if dx else 0)}" y="{k[1] - 10 - (4 if dy else 0)}" width="{20 + (4 if dx else 0)}" height="{20 + (4 if dy else 0)}" fill="url(#p{i})"/>'
        for i, ((*_, k), (dx, dy)) in enumerate(zip(pieces, reach))
    )
    return f'{fills}<g transform="rotate(-8 128 128)" filter="url(#soft)">{squares}{knobs}</g>'


def songs():
    def note(x, y, fill, tilt):
        return (
            f'<g transform="rotate({tilt} {x} {y})"><rect x="{x + 20}" y="{y - 112}" width="17" height="112" rx="8" fill="url(#{fill})"/>'
            f'<path d="M{x + 30} {y - 112} C{x + 50} {y - 88} {x + 82} {y - 80} {x + 68} {y - 40} C{x + 66} {y - 66} {x + 48} {y - 66} {x + 34} {y - 70}Z" fill="url(#{fill})"/></g>'
            + ball(x, y, 35, fill)
        )

    return f'<g filter="url(#soft)">{note(62, 190, "yellow", -8)}{note(164, 166, "blue", 8)}{star(210, 214, 22, "yellow", "#ffc928")}{star(40, 60, 18, "yellow", "#ffc928")}</g>'


def pot():
    leaf = lambda x, y, turn, size: (
        f'<g transform="translate({x} {y}) rotate({turn}) scale({size})"><path d="M0 0 C-34 -30 -30 -80 0 -104 C30 -80 34 -30 0 0Z" fill="url(#leaf)"/>'
        '<path d="M0 -6 V-84" stroke="#dff5b0" stroke-width="5" stroke-linecap="round" opacity=".7"/></g>'
    )
    return (
        down("leaf", "#9fe05a", "#3f9a22")
        + down("clay", "#f79a5c", "#c9592a")
        + down("lip", "#ffb47c", "#dd6f3a")
        + '<g filter="url(#soft)">'
        + leaf(122, 158, -62, 0.95) + leaf(134, 158, 62, 0.95) + leaf(124, 156, -28, 1.15) + leaf(132, 156, 28, 1.15) + leaf(128, 154, 0, 1.3)
        + '<path d="M70 168 H186 L172 236 Q170 246 158 246 H98 Q86 246 84 236Z" fill="url(#clay)"/>'
        '<rect x="58" y="146" width="140" height="32" rx="12" fill="url(#lip)"/>'
        '<rect x="70" y="152" width="90" height="7" rx="3.5" fill="#fff" opacity=".45"/></g>'
    )


def hand():
    skin = 'fill="url(#skin)" stroke="#a5562a" stroke-width="7" stroke-linejoin="round"'
    return (
        down("skin", "#ffd2a3", "#f2a468")
        + down("cuff", "#7cc4ff", "#1f78e6")
        + '<g filter="url(#soft)" transform="rotate(-24 128 128)">'
        '<rect x="88" y="196" width="98" height="46" rx="18" fill="url(#cuff)" stroke="#1259c4" stroke-width="6"/>'
        f'<path d="M96 204 C84 180 62 160 56 140 C50 120 72 112 84 128 L92 138 V34 Q92 14 110 14 Q128 14 128 34 V98 '
        f'Q134 88 147 92 Q156 95 157 106 Q166 98 177 104 Q185 109 185 120 Q196 116 202 126 Q206 134 204 150 C202 176 190 186 184 204Z" {skin}/>'
        '<path d="M128 98 V130 M157 106 V134 M185 120 V142" stroke="#a5562a" stroke-width="6" stroke-linecap="round" fill="none"/>'
        '<rect x="100" y="20" width="20" height="22" rx="9" fill="#ffe9d2"/></g>'
    )


PICTURES = {
    "songs": songs,
    "pot": pot,
    "hand": hand,
    "garden": garden,
    "games": games,
    "sorting": sorting,
    "matching": matching,
    "patterns": patterns,
    "puzzles": puzzles,
}


def main():
    browser = next(b for b in BROWSERS if Path(b).exists())
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
        for name, draw in PICTURES.items():
            page = Path(folder, f"{name}.html")
            shot = Path(folder, f"{name}.png")
            page.write_text(
                "<style>body{margin:0}</style><svg xmlns='http://www.w3.org/2000/svg' width='768' height='768' "
                f"viewBox='-6 -6 268 268'><defs>{DEFS}</defs>{draw()}</svg>",
                encoding="utf-8",
            )
            subprocess.run(
                [browser, "--headless", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={folder}/user",
                 "--default-background-color=00000000", "--window-size=768,768", f"--screenshot={shot}", page.as_uri()],
                check=True, capture_output=True, timeout=60,
            )
            image = Image.open(shot).convert("RGBA")
            image = image.crop(image.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox())
            image.thumbnail((360, 360), Image.LANCZOS)
            image.save(f"assets/images/home/{name}.webp", quality=92)


if __name__ == "__main__":
    main()
