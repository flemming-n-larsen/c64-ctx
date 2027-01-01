---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "Play a finished tune from a raster interrupt, and see how much time it takes."
keywords: [music player, IRQ playback, init, play, raster time, LoadSid]
---

# Play a finished tune
How to play a tune from a music editor in your own program. A raster interrupt calls it once per frame, and a stripe in the border shows how much time it takes.

## facts
- A tune from a music editor has two routines: **init**, called once with the number of the song in A, and **play**, called once per frame.
- A raster interrupt calls play. Choose a line where nothing else has to happen, for example below the picture.
- Many tunes are at `$1000`, with init at `$1000` and play at `$1003`. That is only a custom: the tune's own file gives the real addresses. The place is good, because in bank 0 the VIC-II cannot see the RAM there anyway.
- To see how long the tune takes, change the border color before play and back after it. The height of the stripe is the time.

![C64 screen with a stripe in another color in the lower border](../images/raster-time.png)

## lookup
| address | value | why |
|---|---:|---|
| `$DC0D` | `$7F` | no timer interrupt from CIA 1 |
| `$D01A` | `$01` | interrupt from the raster line |
| `$D011` bit 7, `$D012` | the line | |
| `$0314`, `$0315` | the routine | the KERNAL calls it |
| `$D019` | `$01` | at the end: this interrupt is handled |

With a `.sid` file, Kick Assembler finds the addresses itself:

```text
.var music = LoadSid("tune.sid")

    lda #music.startSong - 1
    jsr music.init              // once
    ...
    jsr music.play              // in every frame

* = music.location "music"
    .fill music.size, music.getData(i)
```

`music.name`, `music.author` and `music.copyright` hold the texts, and `music.songs` the number of songs.

## examples
The short tune at `$1000` takes the place of a real one.

The whole program: [../examples/music/irq-music-player.asm](../examples/music/irq-music-player.asm)

The most important lines:

```kickass excerpt
.const LINE = 251               // below the picture
// ...
start:
    sei
    lda #%01111111              // no timer interrupt from CIA 1
    sta $dc0d
    lda $dc0d
    lda $d011
    and #%01111111
    sta $d011
    lda #LINE
    sta $d012
    lda #%00000001              // interrupt from the raster line
    sta $d01a
    sta $d019
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #0                      // the first song in the file
    jsr $1000
    cli
main:
    jsr load                    // the game or the demo
    jmp main

irq:
    inc $d020                   // the border shows how long it takes
    jsr $1003
    dec $d020
    lda #%00000001
    sta $d019                   // this interrupt is handled
    jmp $ea31                   // KERNAL: keyboard, clock, end of the interrupt
```

## constraints
- `$D019` MUST be written before the interrupt ends, or it comes again at once.
- `JMP $EA31` MUST be used only once per frame, because it reads the keyboard and counts the clock. In other interrupts use `JMP $EA81`.
- The tune uses some bytes in page zero, often `$FB` to `$FE`. The main program MUST NOT use them.
- A tune made for one call per frame plays faster on NTSC: see [pal-ntsc-playback.md](pal-ntsc-playback.md).
- Some tunes need more than one call per frame. Their file says so: see [sid-file-format.md](sid-file-format.md).
- Tunes belong to their authors. Ask before you use one.

## verification
- Covers: the interrupt and the number of calls, on PAL in VICE. Real hardware has not been run.
- The interrupt comes in the right line. Play is called 256 times in 256 frames, while the main program does different work each time.
- `LoadSid` was tried once with Kick Assembler 5.25 and a small `.sid` file of our own: all fields were right, and the data was the same, byte for byte.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the number of calls is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with the interrupt in another line fails the test, as it should.

## links
- sound effects over the tune: [sound-effects.md](sound-effects.md)
- a player with source code: [player.md](player.md)
- tune behind the ROM: [tune-integration.md](tune-integration.md)
- raster interrupts: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- music editors: [../tools/music-editors.md](../tools/music-editors.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
