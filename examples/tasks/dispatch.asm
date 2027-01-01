// Explained in tasks/dispatch.md: Jump to handler number A, four ways, in 11 to 24 cycles, for up to 256 handlers.
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// Each routine jumps to handler number A. The caller uses JSR; the handler ends with RTS.

// 1: the address is put in the JMP
bypatch: {
    asl
    tax
    lda addresses,x
    sta to+1
    lda addresses+1,x
    sta to+2
to: jmp $ffff
}
bypatch_end:

// 2: the address is pushed, and RTS jumps to it. Needs address - 1 in the table. No change in code.
bystack: {
    asl
    tax
    lda minus1+1,x
    pha
    lda minus1,x
    pha
    rts
}
bystack_end:

// 3: the number is put in JMP (table). The table must start on a page.
byindirect: {
    asl
    sta to+1
to: jmp (addresses)
}
byindirect_end:

// 4: the same for 256 handlers, with the table in two halves
bytwohalves: {
    asl
    bcs upper
    sta to+1
to: jmp (addresses)
upper:
    sta to2+1
to2: jmp (addresses + 256)
}
bytwohalves_end:

.align $100
addresses: .fillword 256, handlers + i * 3
minus1:    .fillword 128, handlers + i * 3 - 1

// ---- test: handlers that return their own number ----
.errorif bypatch_end - bypatch != 17, "size"
.errorif bystack_end - bystack != 11, "size"
.errorif byindirect_end - byindirect != 7, "size"
.errorif bytwohalves_end - bytwohalves != 15, "size"
handlers:
    .fill 256, [$a0, i, $60]    // LDY #number, RTS

.macro Every(routine, last) {
    lda #0
    sta $02
next:
    lda $02
    Timed(routine)
    cpy $02
    Equal()
    inc $02
    lda $02
    cmp #<(last + 1)
    bne next
}
start:
    TestInit()
    Every(bypatch, 127)
    Cycles(25, 25)
    Every(bystack, 127)
    Cycles(26, 26)
    Every(byindirect, 127)
    Cycles(13, 13)
    Every(bytwohalves, 255)
    Cycles(15, 16)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
