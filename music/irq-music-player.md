---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "Play a finished tune from a raster interrupt, and see how much time it takes."
keywords: [music player, IRQ playback, init, play, raster time, LoadSid]
---

## facts
- A tune from a music editor has two routines: **init**, called once with the number of the song in A, and **play**, called once per frame.
- A raster interrupt calls play. Choose a line where nothing else has to happen, for example below the picture.
- Many tunes are at `$1000` with init at `$1000` and play at `$1003`. That is only a custom: the tune's own file tells the addresses. The place is good, because the VIC-II cannot see the RAM there in bank 0 anyway.
- Change the border color before play and back after it. The height of the stripe is the time that the tune takes.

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
The short tune at `$1000` stands in the place of a real one.

```kickass
BasicUpstart2(start)
//! run: cycles=12000000

.const LINE = 251               // below the picture

* = $0810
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

irq:                            //! pal: line=251 hits>=300
    inc $d020                   // the border shows how long it takes
    jsr $1003
    dec $d020
    lda #%00000001
    sta $d019                   // this interrupt is handled
    jmp $ea31                   // KERNAL: keyboard, clock, end of the interrupt

// ---- a tune of 100 bytes in the place of a real one: init at $1000, play at $1003 ----
* = $1000
    jmp init
play:
    dec wait
    bne done
    lda #10
    sta wait
    ldx place
    lda #%00100000              // GATE off and on again
    sta $d404
    lda notes,x
    sta $d401
    lda #%00100001
    sta $d404
    inx
    cpx #4
    bne !+
    ldx #0
!:  stx place
done:
    ldx #180
!:  dex                         // a real player takes 5 to 25 lines
    bne !-
    inc calls
    bne !+
    inc calls+1
!:  rts
init:
    asl                         // start of the song in A
    asl
    sta place
    lda #0
    sta calls
    sta calls+1
    sta $d400
    lda #1
    sta wait
    lda #$0a
    sta $d405
    sta $d406
    lda #15
    sta $d418
    rts
wait:  .byte 0
place: .byte 0
notes: .byte 17, 20, 26, 34
calls: .word 0

// ---- test: the tune was called once in every frame ----
.const frames = $02
load: {                         // different work each time
    ldx frames
!:  dex
    bne !-
    lda #100
    cmp $d012
    bne load
!:  cmp $d012
    beq !-
    inc frames
    bne done
    lda calls                   // 256 frames: 255 to 257 calls
    ldy calls+1
    sec
    sbc last
    tax
    tya
    sbc last+1
    tay
    lda calls
    sta last
    lda calls+1
    sta last+1
    lda first
    beq !+
    cpx #0
    bne wrong
    cpy #1
    bne wrong
!:  inc first
    lda first
    cmp #2
    bcc done
passed:                         //! pal: line=101 hits>=1
                                //! picture: images/raster-time.png
done:
    rts
wrong:
    lda #RED
    sta $d020
    jmp *-3
last:  .word 0
first: .byte 0
}
```

## constraints
- `$D019` MUST be written before the interrupt ends, or it comes again at once.
- `JMP $EA31` MUST be used once per frame only: it reads the keyboard and counts the clock. In other interrupts use `JMP $EA81`.
- The tune uses some bytes in page zero, often `$FB` to `$FE`. They MUST NOT be used by the main program.
- A tune for a call every frame plays faster on NTSC: see [pal-ntsc-playback.md](pal-ntsc-playback.md).
- Some tunes want more than one call per frame. Their file says so: see [sid-file-format.md](sid-file-format.md).
- Tunes belong to their authors. Ask before you use one.

## verification
- Covers: the interrupt and the number of calls, on PAL in VICE. Real hardware has not been run.
- The interrupt comes in the right line, and play is called 256 times in 256 frames, while the main program does different work each time.
- `LoadSid` was tried once with Kick Assembler 5.25 and a small `.sid` file of our own: all fields were right, and the data was the same, byte for byte.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when the number of calls is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with the interrupt in another line.

## links
- a player with source: [player.md](player.md)
- tune behind the ROM: [tune-integration.md](tune-integration.md)
- raster interrupts: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)
- music editors: [../tools/music-editors.md](../tools/music-editors.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
