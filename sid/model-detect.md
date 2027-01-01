---
type: reference
domain: sid
granularity: recipe
verified: vice
summary: "Find out in 34 bytes if the SID is a 6581 or an 8580."
keywords: [SID detection, 6581, 8580, SID model, OSC3]
---

## facts
- After TEST is switched off, the oscillator of an 8580 starts one cycle later than that of a 6581. With the highest frequency, OSC3 shows 3 on a 6581 and 2 on an 8580 at the first read.
- Use it to choose the filter values, which differ a lot (see [filter-sweep.md](filter-sweep.md)), or the sounds with mixed waveforms.
- The test makes no sound. GATE stays as it is after a reset, and voice 3 is only used for a few cycles.

## lookup
| first read of `$D41B` | bit 0 | SID |
|---:|---:|---|
| 3 | 1 | 6581 |
| 2 | 0 | 8580 |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=12000000 sid=6581,8580

* = $0810
// Carry set: 6581. Carry clear: 8580. Uses voice 3, without a sound.
detect: {
    sei
!:  lda $d011                   // lines 256-311 have no bad lines
    bpl !-
    lda #$ff
    sta $d412                   // TEST: the oscillator stands at 0
    sta $d40e                   // highest frequency
    sta $d40f
    ldx #%00100000              // sawtooth
    stx $d412                   // it runs
    lda $d41b                   // 3 on a 6581. An 8580 is one cycle later: 2
    ldx #0
    stx $d412
    cli
    lsr
    rts
}
detect_end:
.errorif detect_end - detect != 33, "size"

// ---- test: 256 times the same answer, then show it ----
start:
    ldx #0
    stx different
    jsr detect
    ror first                   // bit 7 = answer
again:
    txa
    pha
    tay                         // start at another place in the frame
!:  dey
    bne !-
    jsr detect
    ror
    eor first
    and #$80
    ora different
    sta different
    pla
    tax
    inx
    bne again
    lda different
    bne wrong
    lda #$93
    jsr $ffd2
    ldy #0
    bit first
    bmi !+
    ldy #5
!:  lda names,y
    beq !+
    jsr $ffd2
    iny
    bne !-
!:  lda #$1b
    sta $d011
    sei
    lda #100
!:  cmp $d012
    bne !-
!:  cmp $d012
    beq !-
    jsr line
    jsr line
passed:                         //! image: pal=f4d10950c393d79b sid=6581
                                //! image: pal=f8d56db23a02182d sid=8580
                                //! pal: line=100 hits>=1
    jsr line
    jmp passed
wrong:
    inc $d020
    jmp wrong
line:
    lda #100
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
    rts
first: .byte 0
different: .byte 0
names: .text "6581" ; .byte 0 ; .text "8580" ; .byte 0
```

## constraints
- There MUST NOT be a bad line or an interrupt between the write to `$D412` and the read. The routine waits for line 256, where there are no bad lines, and switches interrupts off.
- Sprites below line 256 take cycles too. Run the test before sprites are switched on.
- Do not run it while music plays: it uses voice 3.
- A computer with a copy of the SID can give another answer. That was not tested.

## verification
- Covers: the answer with both SID models in VICE. Real hardware has not been run.
- 257 tests in a row give the same answer. The picture shows `6581` or `8580`, and it is another one for each model.
- `scripts/test-vice.ps1` runs the program. It takes the picture once with each model. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that reads the envelope instead.

## links
- differences you can see: [waveforms.md](waveforms.md)
- differences you can hear: [filter-sweep.md](filter-sweep.md)
- registers: [registers.md](registers.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- idea: codebase64.net, [Detecting SID Type — Safe Method](https://codebase64.net/doku.php?id=base:detecting_sid_type_-_safe_method), by SounDemon and Dag Lem — CC BY-NC-SA 4.0
