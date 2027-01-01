---
type: reference
domain: algorithms
granularity: recipe
verified: vice
summary: "Pack data in Kick Assembler and unpack it on the C64: RLE and a simple LZ."
keywords: [compression, RLE, LZ77, unpack, decruncher, packed data]
---

## facts
- Pack on the big computer and only unpack on the C64. The two packers here are Kick Assembler functions, so the data is packed when the program is assembled.
- RLE saves bytes that are repeated. It is good for pictures and screens with large empty areas, and useless for text.
- LZ copies from what is unpacked already. A repeated byte is only a special case: copy from one byte back. So it saves everything that RLE saves, and also patterns and words.
- Data can be unpacked over itself. Put the packed data at the end of the place, with a few bytes more. `Margin` calculates how many.

## lookup
| data | bytes | RLE | cycles to unpack | LZ | cycles to unpack |
|---|---:|---:|---:|---:|---:|
| level map, 40 × 25 tiles | 1000 | 185 | 13119 | 66 | 21235 |
| English text | 690 | 697 | 11467 | 498 | 21250 |
| random bytes | 1000 | 1009 | 16886 | 1009 | 19482 |

| routine | bytes | cycles per byte, inner loop |
|---|---:|---:|
| `unrle` | 70 | repeated 11, others 16 |
| `unlz` | 84 | 19 |

The packed data is a row of blocks:

| first byte | then | meaning |
|---|---|---|
| `$00` | | the end |
| `$01`–`$7F` | so many bytes | take them as they are |
| `$83`–`$FF`, RLE | one byte | write it (first byte − `$80`) times |
| `$83`–`$FF`, LZ | how far back, 1–255 | copy (first byte − `$80`) bytes from there |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

.const from = $fb               // packed data
.const to = $fd                 // the byte before the place it goes to
.const copy = $f9
.const len = $f8

// ---- the packers run in Kick Assembler ----
// Both: 0 = end, 1-127 = so many bytes follow as they are.
// Rle:  $80+n = the next byte n times.
// Lz:   $80+n = copy n bytes that start "the next byte" back in what is unpacked already.
.function Literals(out, data, first, end) {
    .while (first < end) {
        .var n = min(127, end - first)
        .eval out.add(n)
        .for (var i = 0; i < n; i++) .eval out.add(data.get(first + i) & $ff)
        .eval first = first + n
    }
    .return out
}
.function Rle(data) {
    .var out = List()
    .var plain = 0
    .var i = 0
    .while (i < data.size()) {
        .var n = 1
        .while (n < 127 && i + n < data.size() && data.get(i + n) == data.get(i)) .eval n++
        .if (n > 2) {
            .eval Literals(out, data, plain, i)
            .eval out.add($80 + n, data.get(i) & $ff)
            .eval i = i + n
            .eval plain = i
        } else .eval i++
    }
    .eval Literals(out, data, plain, i)
    .return out.add(0)
}
.function Lz(data) {
    .var out = List()
    .var plain = 0
    .var i = 0
    .while (i < data.size()) {
        .var best = 2
        .var back = 0
        .for (var b = 1; b < 256 && b <= i; b++) {
            .var n = 0
            .while (n < 127 && i + n < data.size() && data.get(i + n) == data.get(i + n - b)) .eval n++
            .if (n > best) {
                .eval best = n
                .eval back = b
            }
        }
        .if (back > 0) {
            .eval Literals(out, data, plain, i)
            .eval out.add($80 + best, back)
            .eval i = i + best
            .eval plain = i
        } else .eval i++
    }
    .eval Literals(out, data, plain, i)
    .return out.add(0)
}
// Unpack over itself: put the last packed byte this many bytes after the last unpacked one
.function Margin(packed, size) {
    .var in = 0
    .var out = 0
    .var margin = 0
    .while (packed.get(in) != 0) {
        .var c = packed.get(in)
        .if (c < $80) {
            .eval in = in + 1 + c
            .eval out = out + c
        } else {
            .eval in = in + 2
            .eval out = out + c - $80
        }
        .eval margin = max(margin, (packed.size() - in) - (size - out))
    }
    .return margin
}

* = $0810
unrle: {
    ldy #0
    lda (from),y
    beq done
    bmi run
    sta len
    tay                         // copy len bytes
!:  lda (from),y
    sta (to),y
    dey
    bne !-
    lda len                     // carry is not known: from = from + len + 1
    sec
    adc from
    sta from
    bcc forward
    inc from+1
    bcs forward
run:
    and #$7f
    sta len
    iny
    lda (from),y
    ldy len
!:  sta (to),y
    dey
    bne !-
    clc
    lda from
    adc #2
    sta from
    bcc forward
    inc from+1
forward:
    clc                         // to = to + len
    lda to
    adc len
    sta to
    bcc unrle
    inc to+1
    bcs unrle
done:
    rts
}
unrle_end:

unlz: {
    ldy #0
    lda (from),y
    beq done
    bmi match
    sta len
!:  iny                         // copy len bytes, the first one first
    lda (from),y
    sta (to),y
    cpy len
    bne !-
    tya
    sec                         // from = from + len + 1
    adc from
    sta from
    bcc forward
    inc from+1
    bcs forward
match:
    and #$7f
    sta len
    iny
    lda to                      // copy = to - the next byte
    sec
    sbc (from),y
    sta copy
    lda to+1
    sbc #0
    sta copy+1
    dey
!:  iny                         // must be the first one first
    lda (copy),y
    sta (to),y
    cpy len
    bne !-
    clc
    lda from
    adc #2
    sta from
    bcc forward
    inc from+1
forward:
    clc
    lda to
    adc len
    sta to
    bcc unlz
    inc to+1
    bcs unlz
done:
    rts
}
unlz_end:

// ---- test ----
.encoding "screencode_mixed"
.function Bytes(text) {
    .var l = List()
    .for (var i = 0; i < text.size(); i++) .eval l.add(text.charAt(i))
    .return l
}
.function Level() {             // 25 rows of 40 tiles: sky, hills, platforms, ground
    .var l = List()
    .for (var y = 0; y < 25; y++) .for (var x = 0; x < 40; x++) {
        .var t = 0
        .if (y > 17 + 3 * sin(x / 5)) .eval t = 1
        .if (y == 12 && mod(x, 13) > 7) .eval t = 2 + mod(x, 2)
        .if (y >= 22) .eval t = 4 + mod(x, 2) + 2 * mod(y, 2)
        .eval l.add(t)
    }
    .return l
}
.function Noise() {             // nothing to save: the worst case
    .var l = List()
    .var s = 1
    .for (var i = 0; i < 1000; i++) {
        .eval s = mod(s * 16807, 2147483647)
        .eval l.add((s >> 8) & $ff)
    }
    .return l
}
.var words = "the raster beam draws the picture line by line. a line takes 63 cycles on a pal machine, and the vic "
.eval words = words + "takes 40 of them on every bad line. on the other lines the program has all cycles, unless there are sprites. "
.eval words = words + "each sprite takes two cycles on every line where it is shown, and up to three more to stop the processor. "
.eval words = words + "a stable raster interrupt starts on the same cycle of the same line in every picture. then the program can "
.eval words = words + "change the colors of the screen and the border in the middle of a line, open the borders, and show more "
.eval words = words + "than eight sprites. the program must count its cycles: a branch that is taken takes one cycle more, and "
.eval words = words + "an index that crosses a page takes one cycle more as well. "

.const datas = List().add(Level(), Bytes(words), Noise())
.const rles = List().add(Rle(datas.get(0)), Rle(datas.get(1)), Rle(datas.get(2)))
.const lzs = List().add(Lz(datas.get(0)), Lz(datas.get(1)), Lz(datas.get(2)))
.const target = $7000
.print "bytes " + datas.get(0).size() + " " + datas.get(1).size() + " " + datas.get(2).size()
.print "rle " + rles.get(0).size() + " " + rles.get(1).size() + " " + rles.get(2).size()
.print "lz " + lzs.get(0).size() + " " + lzs.get(1).size() + " " + lzs.get(2).size()
.print "margin " + Margin(rles.get(0),1000) + " " + Margin(lzs.get(0),1000) + " " + Margin(lzs.get(1),datas.get(1).size()) + " " + Margin(lzs.get(2),1000)
.errorif unrle_end - unrle != 70, "size"
.errorif unlz_end - unlz != 84, "size"

.macro Try(routine, packed, data, cycles) {
    ldx #<packed
    ldy #>packed
    jsr begin
    Timed(routine)
    ldx #<data
    ldy #>data
    jsr check
    Cycles(cycles, cycles)
}
.const margin = Margin(lzs.get(1), datas.get(1).size())
.const inside = target + datas.get(1).size() + margin - lzs.get(1).size()
start:
    TestInit()
    Try(unrle, rle0, data0, 13119)
    Try(unrle, rle1, data1, 11467)
    Try(unrle, rle2, data2, 16886)
    Try(unlz, lz0, data0, 21235)
    Try(unlz, lz1, data1, 21250)
    Try(unlz, lz2, data2, 19482)

    ldx #0                      // unpack over itself
!:  .for (var i = 0; i < 4; i++) {
        lda lz1+i*$100,x
        sta inside+i*$100,x
    }
    inx
    bne !-
    ldx #<inside
    ldy #>inside
    jsr begin
    jsr unlz
    ldx #<data1
    ldy #>data1
    jsr check
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

begin:
    stx from
    sty from+1
    lda #<target-1
    sta to
    lda #>target-1
    sta to+1
    rts
check: {                        // all bytes to the end, and "to" stands on the last one
    stx from
    sty from+1
    lda #<target
    sta copy
    lda #>target
    sta copy+1
    ldy #0
next:
    lda copy
    cmp to
    lda copy+1
    sbc to+1
    bcc !+
    lda copy
    cmp to
    bne !+
    lda copy+1
    cmp to+1
    beq last
!:  lda (from),y
    cmp (copy),y
    Equal()
    inc from
    bne !+
    inc from+1
!:  inc copy
    bne next
    inc copy+1
    bne next
last:
    lda (from),y
    cmp (copy),y
    Equal()
    ldy #1
    lda (from),y                // data ends with $5a that is not packed
    cmp #$5a
    Equal()
    rts
}
.macro Data(list) {
    .fill list.size(), list.get(i)
}
* = $3000                       // fixed, so that the cycles stay the same
data0: Data(datas.get(0))
    .byte $5a
data1: Data(datas.get(1))
    .byte $5a
data2: Data(datas.get(2))
    .byte $5a
rle0: Data(rles.get(0))
rle1: Data(rles.get(1))
rle2: Data(rles.get(2))
lz0: Data(lzs.get(0))
lz1: Data(lzs.get(1))
lz2: Data(lzs.get(2))
.errorif * > target, "the data reaches the place it is unpacked to"

#import "measure.asm"
```

## constraints
- A copy in LZ MUST take the first byte first: it can read bytes that it has just written.
- The packer looks only 255 bytes back. A picture of 8000 bytes, where the same pattern is one row higher, needs more: a row of a bitmap is 320 bytes.
- The packer takes the longest copy at each place. That is not always the smallest result.
- Data that cannot be packed grows by one byte for each 127, and one for the end.
- `to` MUST point to the byte before the place.
- To unpack over itself, the packed data MUST end at least `Margin` bytes after the unpacked data: 1 to 8 bytes here.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- Six blocks are unpacked and compared with the original, and also the place where the unpacking stopped.
- The text is unpacked over itself with exactly the margin that was calculated.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with a wrong address to copy from.

## links
- packers as tools: [../tools/crunchers.md](../tools/crunchers.md)
- numbers with fewer than 8 bits: [../tasks/bitstream.md](../tasks/bitstream.md)
- levels from tiles: [../game/tilemaps.md](../game/tilemaps.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: codebase64.net, [RLE pack/unpack](https://codebase64.net/doku.php?id=base:rle_pack_unpack) — CC BY-NC-SA 4.0. The code is this repository's own.
