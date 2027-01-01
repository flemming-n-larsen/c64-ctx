# Explained in drive/directory-art.md: Turns screens from Petmate into directory lines for Kick Assembler. Needs only Python 3.
# In Petmate: a screen of 16 characters in width for each disk, exported as JSON.
# python petmate-to-art.py art.json art.asm       makes the lists ART1, ART2 ... with one name for each line
import json
import sys

WIDTH = 16


def petscii(code, place):
    """From a screen code to the character that LIST shows in the same way inside quotes."""
    if code == 0x60:
        return 0x20                 # the shifted space would end the name
    if code == 0x22:
        sys.exit(f"{place}: a quote ends the name")
    if 0 <= code < 0x20:
        return code + 0x40
    if code < 0x40:
        return code
    if code < 0x60:
        return code + 0x80
    if code < 0x80:
        return code + 0x40
    # reversed letters and some reversed graphics: control codes, which LIST shows instead of obeying them
    if 0x80 < code < 0xa0 and code not in (0x8d, 0x94):     # not RETURN and DELETE
        return code - 0x80
    if 0xc0 <= code < 0xe0 and code != 0xcd:                # not shifted RETURN
        return code - 0x40
    sys.exit(f"{place}: this reversed character cannot be used in a name")


if len(sys.argv) != 3:
    sys.exit("use: python petmate-to-art.py art.json art.asm")
with open(sys.argv[1], encoding="utf-8") as file:
    screens = json.load(file)["framebufs"]

out = ['// Made by petmate-to-art.py\n.encoding "petscii_upper"\n']
for number, screen in enumerate(screens, 1):
    if screen["width"] != WIDTH:
        sys.exit(f"screen {number} is {screen['width']} characters wide, it must be {WIDTH}")
    names = []
    for y in range(screen["height"]):
        codes = screen["screencodes"][y * WIDTH:(y + 1) * WIDTH]
        name = [petscii(c, f"screen {number}, line {y + 1}, column {x + 1}") for x, c in enumerate(codes)]
        names.append('    @"' + "".join(f"\\${c:02x}" for c in name) + '"')
    out.append(f".const ART{number} = List().add(\n" + ",\n".join(names) + "\n)\n")
with open(sys.argv[2], "w", newline="\n") as file:
    file.writelines(out)
