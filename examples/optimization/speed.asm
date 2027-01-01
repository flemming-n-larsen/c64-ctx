// Explained in optimization/speed.md: The same job in several ways, from 37,547 cycles to 4,014, with a guard against slow loops; tested.
// The same job done in several ways. The timer counts the cycles.
BasicUpstart2(start)
//! run: cycles=6000000

.const SCREEN = $0400

* = $0860                       // a place where no loop crosses a page
start:
    sei
    lda #$0b                    // display off: no bad lines,
    sta $d011                   // but only from the next frame
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
again:
    // --- fill 1000 bytes ---
    Begin()
    jsr $e544                   // KERNAL: clear the screen
    End(37547)

    Begin()
    lda #<SCREEN                // pointer in zero page
    sta $fb
    lda #>SCREEN
    sta $fc
    ldx #4
    ldy #0
    lda #32
loop1:
    sta ($fb),y
    iny
    bne loop1
    inc $fc
    dex
    bne loop1
    SamePage(loop1)
    End(11315)

    Begin()
    lda #>SCREEN                // self-modifying: the address is in the code
    sta fill + 2
    ldx #0
    ldy #4
    lda #32
fill:
    sta SCREEN,x
    inx
    bne fill
    inc fill + 2
    dey
    bne fill
    SamePage(fill)
    End(10291)

    Begin()
    lda #32                     // four stores in one loop
    ldx #250
loop2:
    sta SCREEN-1,x
    sta SCREEN+249,x
    sta SCREEN+499,x
    sta SCREEN+749,x
    dex
    bne loop2
    SamePage(loop2)
    End(6253)

    Begin()
    lda #32                     // one store for each row
    ldx #39
loop3:
    .for (var row = 0; row < 25; row++) sta SCREEN + row*40,x
    dex
    bpl loop3
    SamePage(loop3)
    End(5203)

    Begin()
    jsr unrolled                // no loop at all
    End(4014)

    // --- copy 1000 bytes ---
    Begin()
    lda #<$4000                 // two pointers in zero page
    sta $fb
    lda #>$4000
    sta $fc
    lda #<SCREEN
    sta $fd
    lda #>SCREEN
    sta $fe
    ldx #4
    ldy #0
loop4:
    lda ($fb),y
    sta ($fd),y
    iny
    bne loop4
    inc $fc
    inc $fe
    dex
    bne loop4
    SamePage(loop4)
    End(16463)

    Begin()
    lda #>$4000                 // self-modifying: both addresses are in the code
    sta from + 2
    lda #>SCREEN
    sta to + 2
    ldx #0
    ldy #4
from:
    lda $4000,x
to:
    sta SCREEN,x
    inx
    bne from
    inc from + 2
    inc to + 2
    dey
    bne from
    SamePage(from)
    End(14415)

    Begin()
    ldx #250
loop5:
    lda $4000-1,x
    sta SCREEN-1,x
    lda $4000+249,x
    sta SCREEN+249,x
    lda $4000+499,x
    sta SCREEN+499,x
    lda $4000+749,x
    sta SCREEN+749,x
    dex
    bne loop5
    SamePage(loop5)
    End(11215)

    Begin()
    ldx #0                      // whole pages, 1024 bytes: nothing is crossed
loop6:
    lda $4000,x
    sta SCREEN,x
    lda $4100,x
    sta SCREEN+$100,x
    lda $4200,x
    sta SCREEN+$200,x
    lda $4300,x
    sta SCREEN+$300,x
    dex
    bne loop6
    SamePage(loop6)
    End(10497)

    Begin()
    jsr copy
    End(8012)
!:  bit $d011                   // report in line 0
    bpl !-
!:  bit $d011
    bmi !-
passed:                         //! pal: line=0 hits>=10
    jmp again
failed:
    inc $d020
    jmp failed

.macro SamePage(loop) {         // a taken branch to another page costs 1 cycle more
    .errorif floor(loop/256) != floor(*/256), "the loop crosses a page"
}
.macro Begin() {
    lda #$ff
    sta $dd04
    sta $dd05
    lda #$11
    sta $dd0e
}
.macro End(expected) {          // stop the timer and compare
    lda #0
    sta $dd0e
    lda $dd04
    ldx $dd05
    cmp #<($ffff - 5 - expected)
    beq !+
    jmp failed
!:  cpx #>($ffff - 5 - expected)
    beq !+
    jmp failed
!:
}

unrolled:
    lda #32
    .for (var i = 0; i < 1000; i++) sta SCREEN + i
    rts
copy:
    .for (var i = 0; i < 1000; i++) {
        lda $4000 + i
        sta SCREEN + i
    }
    rts
