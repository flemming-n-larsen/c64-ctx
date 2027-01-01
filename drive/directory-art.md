---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "PETSCII art in the directory of every disk, with a mark such as [2/3]; from Petmate to the disk."
keywords: [directory art, dir art, PETSCII, disk directory, hidden files, DEL file, Petmate, disk number]
---

# PETSCII art in the directory
Many demos show a drawing when you list the directory, on every disk, with a mark such as `[2/3]` for disk 2 of 3. Each line of the drawing is the name of a file that does not exist. Kick Assembler can make such a directory when it builds the disk.

## facts
- A name has 16 characters, so the drawing is 16 characters wide. In the `.disk` list of Kick Assembler, an entry without a segment gives a line without a file. With `type="del"` it ends in `DEL`, and it takes 0 blocks.
- `LOAD"*",8,1` finds the first program also when lines of the type `DEL` stand above it. So the program can be in the middle of the drawing, and its name can be a part of it.
- The real files can be on the disk without a line in the directory, with `hide`. The demo then loads them by [track and sector](direct-load.md).
- The title of the disk is shown reversed, above the drawing. The mark with the number also fits there, and the demo can read it to see [which disk is in the drive](direct-load.md).
- Each name begins after a quote. There `LIST` shows most control codes as reversed characters and does not obey them, so a drawing can have some reversed characters too.

## lookup
### From screen codes to names
| screen code | byte in the name | shows |
|---|---|---|
| `$00`–`$1F` | + `$40` | letters |
| `$20`–`$3F` | the same, but not `$22` | digits and signs |
| `$40`–`$5F` | + `$80` | graphics |
| `$60` | `$20` | a space |
| `$61`–`$7F` | + `$40` | graphics |
| `$81`–`$9F` | − `$80`, but not for `$8D` and `$94` | reversed letters |
| `$C0`–`$DF` | − `$40`, but not for `$CD` | reversed graphics |
| all others | | cannot be used |

### Bytes that do not work in a name
| byte | why |
|---|---|
| `$22` | the quote ends the name |
| `$A0` | the filling after a name: the name ends there |
| `$0D`, `$8D` | RETURN |
| `$14` | DELETE takes the last character away |

### Tools
| tool | runs on | use |
|---|---|---|
| [Petmate](https://nurpax.github.io/petmate) | Windows, macOS, Linux | Draw on a screen of 16 characters in width, and export JSON for the script below. Reads the directory of a `.d64`. |
| [Petmate 9](https://github.com/wbochar/petmate9) | Windows, macOS, Linux | The same, and writes a `.d64` with the drawing, always a new disk |
| [DirMaster](https://style64.org/dirmaster/documentation) | Windows | Edit names, types and block counts in a finished image; move lines and put in separators |
| [DART](https://commodore-news.com/news/item/13084/en) by Sparta | Command line | Brings drawings from `.d64` and `.prg` files, also from screen memory, to a `.d64` |
| [cc1541](https://manpages.debian.org/unstable/cc1541/cc1541.1) | Command line | Builds disks with any PETSCII in the names, and prints the options that make the directory of another disk again |

## pictures
![A directory with a drawn frame around the words C64 ATLAS and DISK 3 of 3, playing card signs and a wave](../images/directory-art.png)

The third disk of the example. On the first one, the line with the number is the program.

## examples
### The art in the source
The whole program: [../examples/drive/directory-art.asm](../examples/drive/directory-art.asm). It makes three disks, and shows the directory of each.

`\$` and two digits give one PETSCII character, when the text has an `@` in front:

```kickass excerpt
.encoding "petscii_upper"
.function Title(number) .return "C64 ATLAS  [" + number + "/3]"
.function Number(number) .return @"\$dd  DISK [" + number + @"/3]  \$dd"
```

The first disk. `LOAD"*",8,1` starts the program in the fourth line:

```kickass excerpt
.disk [filename="directory-art-1.d64", name=Title(1), id=" 2027"] {
    [name=TOP,       type="del"],
    [name=NAME,      type="del"],
    [name=MIDDLE,    type="del"],
    [name=Number(1), type="prg", segments="Main"],  // the first program: LOAD"*",8,1 finds it
```

On the other disks that line is a `DEL` too, and the files are hidden:

```kickass excerpt
    [name=Number(2), type="del"],
    [name=CARDS,     type="del"],
    [name=WAVE,      type="del"],
    [name=BOTTOM,    type="del"],
    [name="PART 2",  type="prg", hide, segments="Part2"]    // on the disk, but not in the directory
}
```

### Draw it in Petmate
[../examples/drive/petmate-to-art.py](../examples/drive/petmate-to-art.py) makes the lines for Kick Assembler from a drawing. It needs Python 3 and nothing else.

1. Make a screen of 16 characters in width, with one line for each line of the directory. Draw one screen for each disk, each with its own number.
2. Choose `File`, `Export As...`, `JSON`. Take away the mark at `Current screen only`, or you get one screen.
3. Run the script:

```
python petmate-to-art.py art.json art.asm
```

It writes one list for each screen, `ART1`, `ART2` and so on. Use them in the `.disk`:

```
#import "art.asm"
.disk [filename="demo-1.d64", name="MY DEMO  [1/2]", id=" 2027"] {
    [name=ART1.get(0), type="del"],
    [name=ART1.get(1), type="prg", segments="Main"],
    [name=ART1.get(2), type="del"]
}
```

If a character cannot be used, the script stops and says where it is. One of them is the reversed space, `$A0`, which Petmate draws with when it starts.

## constraints
- A name MUST NOT have more than 16 characters, and the title of the disk neither.
- A `DEL` line MUST NOT be the only thing on the first disk: one line has to be the program.
- The drawing is seen in the color of the cursor. Names have no colors of their own.
- Somebody who switches to lower case with SHIFT and the Commodore key sees letters in place of some graphics.
- One sector of the directory has 8 lines. Hidden files take no line, but they do take blocks, and the number of free blocks shows it.

## verification
- Covers: the directories of three disks as `LIST` shows them, the change from one disk to the next, and `LOAD"*",8,1` with art above the program, in VICE with a 1541. Real hardware has not been run.
- The program loads and lists the directory, and compares the title and all seven lines on the screen, 16 characters each, with the drawing.
- The script was tried with every screen code that it accepts, and every character of the listing in VICE was the same as in the drawing.
- It was also run on files from Petmate 0.8.3 on Windows. Petmate read the directories of the three disks, a screen was drawn by mouse, and all four were exported. The disks made from that file had the same seven names as the first ones, byte for byte, and VICE listed the drawn screen right.
- Quotes, codes that cannot be used, and a screen of another width stop the script with a message.
- The other tools in the table have not been run. What they do is taken from their own pages, and for DART from a news page.
- `scripts/test-vice.ps1` builds the disks and runs the program. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.

## links
- hidden files by track and sector: [direct-load.md](direct-load.md)
- ask for the next disk: [../effects/two-disks.md](../effects/two-disks.md)
- the bytes of a directory: [../io/disk-formats.md](../io/disk-formats.md)
- PETSCII and screen codes: [../charset/petscii.md](../charset/petscii.md)
- more editors: [../tools/graphics-editors.md](../tools/graphics-editors.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1), run against the example of this page.
- `.disk` and `hide`: Kick Assembler manual, chapter 11, in `KickAssembler.pdf`
- JSON from Petmate: [website](https://nurpax.github.io/petmate) and [json.ts](https://github.com/nurpax/petmate/blob/master/src/utils/exporters/json.ts)
- Petmate 9: [changes](https://github.com/wbochar/petmate9/blob/main/CHANGELOG.md) and [d64.ts](https://github.com/wbochar/petmate9/blob/main/src/utils/exporters/d64.ts)
- DirMaster: https://style64.org/dirmaster/documentation
- DART: https://commodore-news.com/news/item/13084/en
- cc1541: https://manpages.debian.org/unstable/cc1541/cc1541.1
- The drawing and the code are this repository's own.
