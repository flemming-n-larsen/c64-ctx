---
type: reference
domain: music
granularity: recipe
verified: vice
summary: "Keep a tune behind the BASIC or KERNAL ROM, or behind the I/O chips."
keywords: [music under ROM, music under I/O, ghost registers, memory map, bank switching]
---

# Keep a tune behind the ROM or the I/O chips
A tune does not have to take up memory that your program needs. It can lie in the RAM behind the BASIC or KERNAL ROM, or behind the I/O chips. This page shows how to call it there.

## facts
- There is RAM behind the ROMs and behind the I/O chips. If the tune is there, the visible memory stays free.
- **Behind a ROM** (`$A000`–`$BFFF`, `$E000`–`$FFFF`): set `$01` to `$35` before the call, and back after it. The CPU can still reach the SID.
- **Behind the I/O chips** (`$D000`–`$DFFF`): set `$01` to `$34`. Now the CPU cannot reach the SID either. The tune must write to 25 bytes in normal memory, and you copy them to the SID after the call. Some music editors can make such a tune; they often call the bytes ghost registers.
- `LOAD` cannot put a file behind the I/O chips. Load it to another place, and copy it with `$01` = `$34`.

## lookup
| `$01` | `$A000`–`$BFFF` | `$D000`–`$DFFF` | `$E000`–`$FFFF` | a tune can be read at |
|---:|---|---|---|---|
| `$37` | BASIC | I/O | KERNAL | `$0200`–`$9FFF`, `$C000`–`$CFFF` |
| `$36` | RAM | I/O | KERNAL | also `$A000`–`$BFFF` |
| `$35` | RAM | I/O | RAM | also `$E000`–`$FFFF` |
| `$34` | RAM | RAM | RAM | everywhere |

## examples
The two small tunes at the end take the place of real ones.

The whole program: [../examples/music/tune-integration.asm](../examples/music/tune-integration.asm)

The most important lines:

```kickass excerpt
// Jump to X/Y with another memory map. A goes in unchanged: the number of the song.
.macro Call(map) {
    stx address
    sty address+1
    ldy $01
    sty old
    ldy #map
    sty $01
    jsr address: $ffff
    ldy old: #0
    sty $01
}
rom_call:                       // tune behind the ROM: the SID is still there
    Call($35)
    rts
io_call: {                      // tune behind the I/O chips: it writes to "regs"
    Call($34)
    ldx #24
!:  lda regs,x
    sta $d400,x
    dex
    bpl !-
    rts
}
// Copy 256 bytes from Y * 256 to X * 256, also behind the ROM and the I/O chips
copy: {
    sty from+1
    stx to+1
    sei
    lda $01
    pha
    lda #$34
    sta $01
    ldx #0
!:  lda from: $ff00,x
    sta to: $ff00,x
    inx
    bne !-
    pla
    sta $01
    cli
    rts
}
```

## constraints
- `$01` MUST be back at its old value before `JMP $EA31`, because the KERNAL is in the ROM.
- While the KERNAL ROM is off, an NMI goes through `$FFFA` in RAM. The RESTORE key makes an NMI, so put the address of an `RTI` there, or the program can stop.
- A tune that writes to `$D400` itself MUST NOT run with `$01` = `$34`. It would write into the RAM behind the SID, and perhaps into itself.
- The copy to the SID takes 25 writes after each call.

## verification
- Covers: both ways with both SID models, in VICE. Real hardware has not been run.
- Two tunes play from the KERNAL interrupt, one at `$E000` and one at `$D000`. The envelope of voice 3 shows that both reach the SID, and the KERNAL prints after each of them.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when both tunes were heard. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that keeps the I/O chips on fails the test, as it should.

## links
- play a tune: [irq-music-player.md](irq-music-player.md)
- `$01`: [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md)
- processor port: [../io/processor-port.md](../io/processor-port.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- idea: codebase64.net, [Avoiding the $D000-$DFFF issue for playing music](https://codebase64.net/doku.php?id=base:avoiding_the_d000-_dfff_issue_for_playing_music), by Conrad — CC BY-NC-SA 4.0. The code is this repository's own.
