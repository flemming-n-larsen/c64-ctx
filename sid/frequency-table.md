---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Note tables for PAL and NTSC, the formula, and code that picks the right one."
keywords: [frequency table, notes, PAL notes, NTSC notes, A440, pitch]
---

# Note frequencies for PAL and NTSC
The numbers to write to the SID for each note, with one table for PAL and one for NTSC. You also get the formula, and code that finds out which table to use.

## facts
- The number in the frequency register is Hz × 16777216 / cycles per second. PAL has 985248 cycles per second, NTSC 1022727.
- A tune that uses the PAL table sounds 3.8 % too high on NTSC. That is two thirds of a semitone. A program for both systems therefore needs two tables.
- To go one note higher, multiply by 1.0595, the twelfth root of 2. To go one octave higher, multiply by 2. Kick Assembler calculates the whole table with one `.function` and two lines of `.fill`.
- Do not calculate the octaves by doubling the lowest one. The low numbers are rounded, and the error doubles each time.

## lookup
The columns 0 to 7 are the octaves. Octave 4 has the A of 440 Hz. The number of a note is 12 × octave + its place in the octave.

### PAL

| note | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| C | `$0116` | `$022D` | `$045A` | `$08B4` | `$1167` | `$22CE` | `$459C` | `$8B39` |
| C# | `$0127` | `$024E` | `$049C` | `$0938` | `$1270` | `$24E0` | `$49C0` | `$9380` |
| D | `$0139` | `$0271` | `$04E2` | `$09C4` | `$1389` | `$2711` | `$4E23` | `$9C45` |
| D# | `$014B` | `$0296` | `$052D` | `$0A59` | `$14B2` | `$2964` | `$52C8` | `$A590` |
| E | `$015F` | `$02BE` | `$057B` | `$0AF7` | `$15ED` | `$2BDA` | `$57B4` | `$AF68` |
| F | `$0174` | `$02E7` | `$05CF` | `$0B9D` | `$173B` | `$2E76` | `$5CEB` | `$B9D6` |
| F# | `$018A` | `$0314` | `$0627` | `$0C4E` | `$189C` | `$3139` | `$6272` | `$C4E3` |
| G | `$01A1` | `$0342` | `$0685` | `$0D0A` | `$1A13` | `$3426` | `$684C` | `$D099` |
| G# | `$01BA` | `$0374` | `$06E8` | `$0DD0` | `$1BA0` | `$3740` | `$6E80` | `$DD00` |
| A | `$01D4` | `$03A9` | `$0751` | `$0EA2` | `$1D45` | `$3A89` | `$7512` | `$EA24` |
| A# | `$01F0` | `$03E0` | `$07C1` | `$0F81` | `$1F02` | `$3E04` | `$7C08` | `$F810` |
| B | `$020E` | `$041B` | `$0837` | `$106D` | `$20DA` | `$41B4` | `$8368` | — |

### NTSC

| note | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| C | `$010C` | `$0218` | `$0431` | `$0862` | `$10C4` | `$2188` | `$430F` | `$861E` |
| C# | `$011C` | `$0238` | `$0471` | `$08E2` | `$11C3` | `$2386` | `$470C` | `$8E18` |
| D | `$012D` | `$025A` | `$04B4` | `$0969` | `$12D1` | `$25A3` | `$4B46` | `$968B` |
| D# | `$013F` | `$027E` | `$04FC` | `$09F8` | `$13F0` | `$27E0` | `$4FBF` | `$9F7F` |
| E | `$0152` | `$02A4` | `$0548` | `$0A90` | `$151F` | `$2A3F` | `$547D` | `$A8FB` |
| F | `$0166` | `$02CC` | `$0598` | `$0B30` | `$1661` | `$2CC2` | `$5984` | `$B307` |
| F# | `$017B` | `$02F7` | `$05ED` | `$0BDB` | `$17B6` | `$2F6B` | `$5ED6` | `$BDAC` |
| G | `$0192` | `$0324` | `$0648` | `$0C8F` | `$191E` | `$323D` | `$647A` | `$C8F4` |
| G# | `$01AA` | `$0354` | `$06A7` | `$0D4E` | `$1A9D` | `$353A` | `$6A73` | `$D4E7` |
| A | `$01C3` | `$0386` | `$070C` | `$0E19` | `$1C32` | `$3864` | `$70C8` | `$E18F` |
| A# | `$01DE` | `$03BC` | `$0778` | `$0EF0` | `$1DDF` | `$3BBE` | `$777D` | `$EEF9` |
| B | `$01FA` | `$03F5` | `$07E9` | `$0FD3` | `$1FA6` | `$3F4C` | `$7E97` | `$FD2F` |

## examples
The whole program: [../examples/sid/frequency-table.asm](../examples/sid/frequency-table.asm)

The most important lines:

```kickass excerpt
.const note = $02
// ...
// ---- the table: A of octave 4 is 440 Hz, and note 57 of 96 ----
.const PAL = 985248             // cycles per second
.const NTSC = 1022727
.function Note(n, clock) .return round(440 * pow(2, (n - 57) / 12) * 16777216 / clock)
pal_low:   .fill 95, <Note(i, PAL)
pal_high:  .fill 95, >Note(i, PAL)
ntsc_low:  .fill 96, <Note(i, NTSC)
ntsc_high: .fill 96, >Note(i, NTSC)
.errorif Note(95, PAL) < 65536, "the highest B is possible on PAL"

// X = note. Frequency of voice 3 for this machine.
play: {
    lda is_ntsc
    bne !+
    lda pal_low,x
    sta $d40e
    lda pal_high,x
    sta $d40f
    rts
!:  lda ntsc_low,x
    sta $d40e
    lda ntsc_high,x
    sta $d40f
    rts
}
is_ntsc: .byte 0

// Carry set: 262 or 263 lines, NTSC. Carry clear: 312 lines, PAL.
system: {                       // changes A and X
!:  bit $d011                   // wait for line 256
    bpl !-
!:  lda $d012
    bit $d011
    bpl !+                      // line 0
    tax
    jmp !-
!:  txa                         // the last line: 261, 262 or 311
    cmp #20
    lda #0
    rol
    eor #1
    lsr
    rts
}
```

## constraints
- B-7 does not fit in 16 bits on PAL.
- The lowest notes are at most 0.18 % wrong, because the register only takes whole numbers. That is 3 cents; a semitone is 100 cents.
- `system` waits for the end of the frame and needs interrupts off. It MUST run once at the start, not in every frame.
- The oldest NTSC chips have 262 lines of 64 cycles, and other countries had other clocks. Their pitch was not measured here.

## verification
- Covers: the frequency of every note, on PAL and NTSC, in VICE. Real hardware has not been run.
- 95 notes were run on PAL and on NTSC. The time of 1 to 128 waves of the sawtooth is measured in cycles and compared with the frequency in Hz. The difference is at most 128 cycles of 33000 to 60000.
- The two tables on this page come from the same formula as the tables in the program.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that is tuned to 450 Hz fails the test, as it should.

## links
- the formula in use: [play-note.md](play-note.md)
- a tune at the right speed on both: [../music/pal-ntsc-playback.md](../music/pal-ntsc-playback.md)
- PAL and NTSC: [../vic/variants.md](../vic/variants.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- idea: codebase64.net, [How to calculate your own SID frequency table](https://codebase64.net/doku.php?id=base:how_to_calculate_your_own_sid_frequency_table), by FTC — CC BY-NC-SA 4.0
