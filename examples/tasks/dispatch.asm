// Explained in tasks/dispatch.md: Jump to handler number A, seven ways, in 6 to 24 cycles.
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

// 5: handler n starts at the page first_page + n. The lowest bits of first_page must be 0.
.const first_page = $40
bypage: {
    ora #first_page
    sta to+2
to: jmp $ff00
}
bypage_end:

// 6: A is the low byte of the address. All handlers start in one page.
bylow: {
    sta to+1
to: jmp one_page
}
bylow_end:

// 7: a whole list of addresses - 1 in the stack. The RTS of each handler starts the next one.
.const list = $0120
bylist: {
    tsx
    stx list_done+1
    ldx #<(list - 1)
    txs
    rts
}
list_done:                      // the last address in the list
    ldx #0                      // the stack pointer from before
    txs
    rts
bylist_end:

.align $100
addresses: .fillword 256, handlers + i * 3
minus1:    .fillword 128, handlers + i * 3 - 1

// ---- test: handlers that return their own number ----
.errorif bypatch_end - bypatch != 17, "size"
.errorif bystack_end - bystack != 11, "size"
.errorif byindirect_end - byindirect != 7, "size"
.errorif bytwohalves_end - bytwohalves != 15, "size"
.errorif bypage_end - bypage != 8, "size"
.errorif bylow_end - bylow != 6, "size"
.errorif bylist_end - bylist != 12, "size"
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
    Every(bypage, 15)
    Cycles(11, 11)
    ldx #0
low:
    txa                         // 64 handlers, 4 bytes apart
    Timed(bylow)
    stx $02
    cpy $02
    Equal()
    inx
    inx
    inx
    inx
    bne low
    Cycles(9, 9)

    jsr make_list
    ldy #0
    Timed(bylist)
    cpy #16
    Equal()
    Cycles(20 + 16*12, 20 + 16*12)  // each handler takes 6 itself, and RTS 6

    jsr make_list               // a handler with a JSR
    lda #<(with_jsr - 1)
    sta list + 2*5
    lda #>(with_jsr - 1)
    sta list + 2*5 + 1
    ldy #0
    jsr bylist
    cpy #16                     // the rest of the list still runs
    Equal()
    lda list + 2*5              // but the used address is gone
    cmp #<(after_jsr - 1)
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

make_list:
    ldx #2*17-1
!:  lda list_source,x
    sta list,x
    dex
    bpl !-
    rts
list_source:
    .fillword 16, steps + i * 6 - 1
    .word list_done - 1
with_jsr:
    iny
    jsr after_jsr + 1
after_jsr:
    rts
    rts
steps:                          // each step fails when it is not its turn
    .fill 16, [$c0, i, $d0, 92 - i * 6, $c8, $60]    // CPY #i, BNE wrong, INY, RTS
wrong:
    Fail()

#import "measure.asm"

* = first_page * $100
    .for (var i = 0; i < 16; i++) {
        .align $100
        ldy #i
        rts
    }
.align $100
one_page:
    .fill 64, [$a0, i * 4, $60, 0]
