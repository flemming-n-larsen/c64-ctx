// Explained in math/compare.md: Compare 8- and 16-bit numbers, signed or unsigned, and which branch to use.
BasicUpstart2(start)
//! run: cycles=21000000

.const a16 = $fb                // two bytes, low byte first
.const b16 = $fd
.const m8  = $f9
.const LOW  = 30
.const HIGH = 100

* = $0810
// A in LOW-HIGH: carry clear. Else carry set. A is changed.
inrange: {
    sec
    sbc #LOW
    cmp #HIGH-LOW+1
    rts
}
inrange_end:

// signed A < signed m8: BMI jumps after the call. Else BPL jumps.
less8signed: {
    sec
    sbc m8
    bvc !+
    eor #$80
!:  rts
}
less8signed_end:

// a16 < b16: carry clear (BCC). a16 >= b16: carry set (BCS).
less16: {
    lda a16
    cmp b16
    lda a16+1
    sbc b16+1
    rts
}
less16_end:

// signed a16 < signed b16: BMI jumps after the call. Else BPL jumps.
less16signed: {
    lda a16
    cmp b16
    lda a16+1
    sbc b16+1
    bvc !+
    eor #$80
!:  rts
}
less16signed_end:

// a16 = b16: BEQ jumps after the call
equal16: {
    lda a16
    cmp b16
    bne !+
    lda a16+1
    cmp b16+1
!:  rts
}
equal16_end:

// ---- test ----
.const edges = List().add(0,1,2,127,128,129,254,255,256,257,258,511,512,$1234,$12ff,$1300,$7eff,$7f00,$7f80,$7fff,$8000,$8001,$80ff,$8100,$8180,$c000,$fdff,$fe00,$feff,$ff00,$ff01,$ff7f,$ff80,$ff81,$fffe,$ffff)
.const COUNT = edges.size()
.const signedlist = List()
.for (var i = 0; i < COUNT; i++) .eval signedlist.add(edges.get(i) < 32768 ? edges.get(i) : edges.get(i) - 65536)
.eval signedlist.sort()
.const n = $02
.const m = $03
.errorif inrange_end - inrange != 6, "size"
.errorif less8signed_end - less8signed != 8, "size"
.errorif less16_end - less16 != 9, "size"
.errorif less16signed_end - less16signed != 13, "size"
.errorif equal16_end - equal16 != 11, "size"

start:
    TestInit()
    ldx #0
range:
    txa
    Timed(inrange)
    lda #0
    rol
    cmp outside,x
    Equal()
    inx
    bne range
    Cycles(6, 6)

    stx n                       // all 65536 pairs of signed bytes
    stx m
signed8:
    lda m
    sta m8
    lda n
    Timed(less8signed)
    php
    lda n                       // the same question for unsigned numbers, 128 higher
    eor #$80
    sta a16
    lda m
    eor #$80
    cmp a16
    beq notless
    bcc notless
    plp
    bmi next8
bad: Fail()
notless:
    plp
    bmi bad
next8:
    inc n
    bne signed8
    inc m
    bne signed8
    Cycles(8, 9)

// All pairs from two lists that are sorted already: a < b exactly when n < m.
pairs:
    ldx n
    ldy m
    lda ulow,x
    sta a16
    lda uhigh,x
    sta a16+1
    lda ulow,y
    sta b16
    lda uhigh,y
    sta b16+1
    Timed(less16)
    lda #0
    rol
    sta result
    cpx m
    lda #0
    rol
    cmp result: #0
    Equal()
    jsr nextpair
    bne pairs
    Cycles(12, 12)
equals:
    ldx n
    ldy m
    lda ulow,x
    sta a16
    lda uhigh,x
    sta a16+1
    lda ulow,y
    sta b16
    lda uhigh,y
    sta b16+1
    Timed(equal16)
    beq same
    cpx m
    bne !+
    Fail()
same:
    cpx m
    Equal()
!:  jsr nextpair
    bne equals
    Cycles(9, 14)
spairs:
    ldx n
    ldy m
    lda slow,x
    sta a16
    lda shigh,x
    sta a16+1
    lda slow,y
    sta b16
    lda shigh,y
    sta b16+1
    Timed(less16signed)
    bmi isless
    cpx m
    bcs !+
    Fail()
isless:
    cpx m
    Less()
!:  jsr nextpair
    bne spairs
    Cycles(15, 16)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

nextpair:
    inc n
    lda n
    cmp #COUNT
    bne !+
    lda #0
    sta n
    inc m
    lda m
    cmp #COUNT
    bne !+
    lda #0
    sta m
!:  ora n
    rts

ulow:  .fill COUNT, <edges.get(i)
uhigh: .fill COUNT, >edges.get(i)
slow:  .fill COUNT, <signedlist.get(i)
shigh: .fill COUNT, >signedlist.get(i)
outside: .fill 256, i >= LOW && i <= HIGH ? 0 : 1

#import "measure.asm"
