// Explained in kernal/registers.md: What goes in and comes out of every KERNAL call, and which registers it changes.
BasicUpstart2(start)
//! run: cycles=27000000
//! disk: empty

.const enable = $0810            // the two routines and names have fixed addresses
.const onekey = $0820
.const wname  = $0840
.const pname  = $0848

.const A = 1                    // for the two columns with registers
.const X = 2
.const Y = 4

.var calls = List()
.macro Call(name, address, given, a, x, y, carryIn, kept) {
    .eval calls.add(List().add(address, given, a, x, y, carryIn, kept))
}
//    name      address given  A     X      Y      C  kept
Call("RAMTAS", $ff87,  0,     0,    0,     0,     0, 0)
Call("RESTOR", $ff8a,  0,     0,    0,     0,     0, 0)
Call("IOINIT", $ff84,  0,     0,    0,     0,     0, Y)
Call("CINT",   $ff81,  0,     0,    0,     0,     0, 0)
Call("",       enable, 0,     0,    0,     0,     0, A|X|Y)
Call("SETMSG", $ff90,  0,     0,    0,     0,     0, X|Y)
Call("SETMSG", $ff90,  A,     0,    0,     0,     0, A|X|Y)      // A = status, which is 0
Call("MEMTOP", $ff99,  0,     0,    0,     0,     1, A)
Call("MEMTOP", $ff99,  X|Y,   0,    0,     $a0,   0, A|X|Y)
Call("MEMBOT", $ff9c,  0,     0,    0,     0,     1, A)
Call("MEMBOT", $ff9c,  X|Y,   0,    0,     $08,   0, A|X|Y)
Call("SCNKEY", $ff9f,  0,     0,    0,     0,     0, 0)
Call("SETTMO", $ffa2,  0,     0,    0,     0,     0, A|X|Y)
Call("IOBASE", $fff3,  0,     0,    0,     0,     0, A)
Call("SCREEN", $ffed,  0,     0,    0,     0,     0, A)
Call("PLOT",   $fff0,  0,     0,    0,     0,     1, A)
Call("PLOT",   $fff0,  X|Y,   0,    5,     6,     0, X|Y)
Call("CHROUT", $ffd2,  A,     $41,  0,     0,     0, A|X|Y)
Call("RDTIM",  $ffde,  0,     0,    0,     0,     0, 0)
Call("SETTIM", $ffdb,  0,     0,    0,     0,     0, A|X|Y)
Call("UDTIM",  $ffea,  0,     0,    0,     0,     0, Y)
Call("STOP",   $ffe1,  0,     0,    0,     0,     0, X|Y)
Call("GETIN",  $ffe4,  0,     0,    0,     0,     0, X|Y)
Call("",       onekey, A,     $41,  0,     0,     0, A|X|Y)
Call("GETIN",  $ffe4,  0,     0,    0,     0,     0, 0)
Call("VECTOR", $ff8d,  X|Y,   0,    0,     $c8,   1, X)
Call("VECTOR", $ff8d,  X|Y,   0,    0,     $c8,   0, X)
Call("SETNAM", $ffbd,  A|X|Y, 5,    <wname, >wname, 0, A|X|Y)
Call("SETLFS", $ffba,  A|X|Y, 2,    8,     2,     0, A|X|Y)
Call("OPEN",   $ffc0,  0,     0,    0,     0,     0, 0)
Call("CHKOUT", $ffc9,  X,     0,    2,     0,     0, Y)
Call("CHROUT", $ffd2,  A,     $41,  0,     0,     0, A|X|Y)
Call("CLRCHN", $ffcc,  0,     0,    0,     0,     0, Y)
Call("CLOSE",  $ffc3,  A,     2,    0,     0,     0, Y)          // Y too is changed when another file stays open
Call("SETNAM", $ffbd,  A|X|Y, 1,    <wname, >wname, 0, A|X|Y)
Call("SETLFS", $ffba,  A|X|Y, 2,    8,     2,     0, A|X|Y)
Call("OPEN",   $ffc0,  0,     0,    0,     0,     0, 0)
Call("CHKIN",  $ffc6,  X,     0,    2,     0,     0, Y)
Call("CHRIN",  $ffcf,  0,     0,    0,     0,     0, X|Y)
Call("READST", $ffb7,  0,     0,    0,     0,     0, X|Y)
Call("CLALL",  $ffe7,  0,     0,    0,     0,     0, Y)
Call("SETNAM", $ffbd,  A|X|Y, 1,    <pname, >pname, 0, A|X|Y)
Call("SETLFS", $ffba,  A|X|Y, 1,    8,     1,     0, A|X|Y)
Call("SAVE",   $ffd8,  A|X|Y, $fb,  $20,   $c1,   0, 0)
Call("LOAD",   $ffd5,  A|X|Y, 0,    0,     $c0,   0, 0)
Call("LISTEN", $ffb1,  A,     8,    0,     0,     0, X|Y)
Call("SECOND", $ff93,  A,     $6f,  0,     0,     0, X|Y)
Call("CIOUT",  $ffa8,  A,     'i',  0,     0,     0, A|X|Y)
Call("UNLSN",  $ffae,  0,     0,    0,     0,     0, X|Y)
Call("TALK",   $ffb4,  A,     8,    0,     0,     0, X|Y)
Call("TKSA",   $ff96,  A,     $6f,  0,     0,     0, X|Y)
Call("ACPTR",  $ffa5,  0,     0,    0,     0,     0, X|Y)
Call("UNTLK",  $ffab,  0,     0,    0,     0,     0, X|Y)
Call("",       onekey, A,     13,   0,     0,     0, A|X|Y)
Call("CHRIN",  $ffcf,  0,     0,    0,     0,     0, X|Y)

.macro Column(n) { .fill calls.size(), calls.get(i).get(n) }

* = enable
    cli
    rts

* = onekey                      // as if a key was pressed
    sta $0277
    pha
    lda #1
    sta $c6
    pla
    rts

.encoding "petscii_upper"
* = wname
    .text "E,S,W"
* = pname
    .text "P"

* = $0900
// ---- test ----
start:
    sei
    lda #$00                    // for SAVE: from $c000
    sta $fb
    lda #$c0
    sta $fc
    ldx #0
next:
    stx row
    lda lo,x
    sta target
    lda hi,x
    sta target+1
    ldy pass                    // every register that is not given gets a start value
    lda freea,y
    sta ina
    lda freex,y
    sta inx
    lda freey,y
    sta iny
    lda given,x
    lsr
    bcc !+
    ldy ga,x
    sty ina
!:  lsr
    bcc !+
    ldy gx,x
    sty inx
!:  lsr
    bcc !+
    ldy gy,x
    sty iny
!:  lda gc,x
    lsr
    lda ina
    ldx inx
    ldy iny
    jsr target: $ffff
    php
    cld
    sta outa
    stx outx
    sty outy
    ldx #0                      // which registers are the same as before?
    cmp ina
    bne !+
    ldx #A
!:  lda outx
    cmp inx
    bne !+
    txa
    ora #X
    tax
!:  lda outy
    cmp iny
    bne !+
    txa
    ora #Y
    tax
!:  txa
    plp
    ldx row
    ldy pass
    bne second
    sta seen,x
    jmp more
second:
    sta seen2,x
more:
    lda #$00
    sta $fb
    lda #$c0
    sta $fc
    inx
    cpx #calls.size()
    beq !+
    jmp next
!:  ldx pass
    bne done
    inc pass
    inc wname                   // another file name in the second round
    inc pname
    sei
    ldx #0
    jmp next
done:
    ldx #calls.size() - 1       // exactly the registers in the table are kept
!:  lda seen,x
    and seen2,x
    cmp kept,x
    Equal()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

row:    .byte 0
pass:   .byte 0
ina:    .byte 0
inx:    .byte 0
iny:    .byte 0
outa:   .byte 0
outx:   .byte 0
outy:   .byte 0
freea:  .byte $12, $c9
freex:  .byte $34, $7b
freey:  .byte $56, $8d
lo:     .fill calls.size(), <calls.get(i).get(0)
hi:     .fill calls.size(), >calls.get(i).get(0)
given:  Column(1)
ga:     Column(2)
gx:     Column(3)
gy:     Column(4)
gc:     Column(5)
kept:   Column(6)
seen:   .fill calls.size(), 0
seen2:  .fill calls.size(), 0

#import "measure.asm"
