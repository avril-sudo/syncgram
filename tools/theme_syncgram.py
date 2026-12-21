"""Rewrites the bundled Telegram theme (nicegram-theme.txt) into Syncgram Night,
a dark theme built from the Syncthekey Qt palette.

Palette source: C:\\Users\\Professional\\Desktop\\CONCRETNO\\ZilchKeyHunter\\qt\\Theme.qml
Qt base colour is 0xRRGGBB (alpha-less), Telegram theme uses AARRGGBB / RRGGBB.
"""

import os
import re
import shutil
import sys

ROOT = r"C:\Users\Professional\Desktop\123"
THEME = os.path.join(
    ROOT, "Nicegram-iOS-master", "Telegram", "Telegram-iOS", "Resources", "Nicegram", "nicegram-theme.txt"
)
ORIG_BACKUP = os.path.join(ROOT, "syncgram", "original-nicegram-theme.txt")

# Syncthekey palette (qt/Theme.qml)
ACCENT = "4e6cec"        # #4E6CEC
ACCENT_HOVER = "6480f8"  # #6480F8
ACCENT_SOFT = "1e284a"   # #1E284A
BG = "090b10"            # #090B10
SURFACE = "12151c"       # #12151C
SURFACE_HOVER = "171b23" # #171B23
INPUT = "0c0f14"         # #0C0F14
BORDER = "1f252f"        # #1F252F
HAIRLINE = "191e27"      # #191E27
TEXT = "f2f4f8"          # #F2F4F8
TEXT_SOFT = "d8dee9"     # #D8DEE9
MUTED = "878f9e"         # #878F9E
DIM = "5c6472"           # #5C6472
WARN = "e4585b"          # #E4585B
OK = "55c98a"            # #55C98A

COLOR_RE = re.compile(r"(?<=[: ])([0-9a-fA-F]{6}|[0-9a-fA-F]{8})(?=\s*$)")

EXACT = {
    "cfab73": ACCENT,
    # outgoing bubbles: the accent, one step darker so white text holds
    "ae8e5d": "3d56c4",
    "a7762b": "3046a8",
    "a58658": "33489e",
    # semantic
    "e96058": WARN,
    "ff2d55": WARN,
    "67b231": OK,
    "2dba45": OK,
    "fe3824": WARN,
    "f5ba06": ACCENT_HOVER,   # text highlight
    "0b9ce1": ACCENT_HOVER,   # secret chat titles / icons
    # surfaces
    "1f1f1f": SURFACE,
    "1a1a1a": "0e1118",
    "2b2b2b": SURFACE_HOVER,
    "262626": BORDER,
    "2d2d2d": "1b2029",
    "303030": BORDER,
    "363636": BORDER,
    "454545": DIM,
    "7e7e7e": MUTED,
    "7e7e87": MUTED,
    "8e8e93": MUTED,
    "151515": BG,
    "000000": BG,
    "f2f2f7": INPUT,
    "b6b6bb": MUTED,
    # stray light-coloured chart / input bits from the original file
    "c8c7cc": OK,
    "f2f1f7": WARN,
    "f5f5fb": TEXT,
    "c5c7cd": TEXT,
    "cad4de": BORDER,
    "6d6d72": MUTED,
    # translucent layers
    "a5a5a5a5": "a5" + DIM,
    "99525252": "99" + MUTED,
    "4c000000": "4c" + DIM,
    "901a1a1a": "99090b10",
    "901f1f1f": "99090b10",
    "7f000000": "7f090b10",
    "99000000": "99090b10",
    "33000000": "33090b10",
    "402b2b2b": "40" + ACCENT,
    "3f748391": "3f" + ACCENT_SOFT,
    "4c182d3b": "33" + ACCENT,
    "7f252529": "7f" + MUTED,
    "33252529": "33" + BORDER,
    "997947": ACCENT_SOFT,
    "a5ffffff": TEXT_SOFT,
    "19000000": "19000000",
}

# alpha + old-grey pairs (e.g. 4ccfab73, 157e7e7e, 19cfab73)
def combo(tok):
    if len(tok) == 8:
        alpha, rgb = tok[:2], tok[2:]
        if rgb == "cfab73":
            return alpha + ACCENT
        if rgb == "7e7e7e":
            return alpha + MUTED
    return None


def convert_line(lineno, line, in_override_section):
    s = line
    stripped = s.strip()
    key = stripped.split(":", 1)[0].strip() if ":" in stripped else ""

    # bare keys without a leading colon (yaml-ish entries like "  itemBg: x")
    m = re.search(r"^(\s*[A-Za-z0-9_]+:\s*)([0-9a-fA-F]{6,8})\s*$", s)
    if not m:
        return s
    key = m.group(1).split(":")[0].strip()
    tok = m.group(2).lower()

    # context overrides first: the theme's input controls use the Syncthekey input fill/stroke
    override = None
    if key in ("inputBg", "stickersSearchBg", "gifsBg", "inputHollowBg"):
        override = INPUT
    elif key in ("inputStroke", "inputBorder"):
        override = BORDER
    elif key == "freeInputField":
        override = None
    if key == "bg" and in_override_section:
        override = INPUT
    elif key == "stroke" and in_override_section:
        override = BORDER
    elif key == "pinnedItemBg":
        override = SURFACE_HOVER

    if key in ("title_separator",):
        override = BORDER

    if override is not None:
        return m.group(1) + override + "\n"

    new = EXACT.get(tok)
    if new is None:
        new = combo(tok)
    if new is None:
        new = tok  # white / clear / untouched translucent whites
    return m.group(1) + new + "\n"


def main():
    text = open(THEME, encoding="utf-8").read()
    if not os.path.exists(ORIG_BACKUP):
        shutil.copy2(THEME, ORIG_BACKUP)
    lines = open(ORIG_BACKUP if "Syncgram" in text.splitlines()[0] else THEME, encoding="utf-8").read().splitlines(keepends=True)

    out = []
    section = ""
    for i, line in enumerate(lines, 1):
        if i == 1:
            out.append("name: Syncgram\n")
            continue
        stripped = line.strip()
        m2 = re.match(r"^(\s*)([A-Za-z0-9_]+):\s*$", line)
        if m2:
            if len(m2.group(1)) <= 2:
                section = m2.group(2)
            out.append(line)
            continue
        in_override = section == "freeInputField"
        if section == "itemInputField":
            # the input field block is dark now: its text must not inherit 000000 -> BG
            m3 = re.match(r"^(\s*)(primary|stroke|bg):\s*([0-9a-fA-F]{6,8})\s*$", line)
            if m3:
                repl = {"bg": INPUT, "stroke": BORDER, "primary": TEXT}[m3.group(2)]
                out.append(m3.group(1) + m3.group(2) + ": " + repl + "\n")
                continue
        out.append(convert_line(i, line, in_override))

    new_text = "".join(out)
    with open(THEME, "w", encoding="utf-8", newline="") as f:
        f.write(new_text)

    # report
    toks = sorted(set(t.lower() for t in re.findall(r"\b[0-9a-fA-F]{6,8}\b", new_text)))
    print("theme written:", THEME, "| lines:", len(out))
    print("distinct colour tokens:", ", ".join(toks))


if __name__ == "__main__":
    main()
