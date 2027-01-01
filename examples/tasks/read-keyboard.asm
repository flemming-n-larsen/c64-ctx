// Explained in tasks/read-keyboard.md: Get a key with `GETIN`, wait for one, and see which key is down now.
BasicUpstart2(start)
//! run: cycles=7000000

.const GETIN = $ffe4
.const STOP  = $ffe1

* = $0810
// Wait for a key: PETSCII code in A
waitkey: {
    jsr GETIN
    beq waitkey                 // 0 = no key
    rts
}

// ---- test ----
start:
    jsr GETIN                   // empty the buffer
    bne start
    jsr GETIN
    cmp #0                      // no key: 0, at once
    Equal()
    lda $cb                     // the key that is down now: 64 = none
    cmp #64
    Equal()
    jsr STOP                    // the STOP key is not down
    bne !+
    Fail()
!:  lda #'A'                    // as if A and then RETURN were pressed
    sta $0277                   // the keyboard buffer, 10 bytes
    lda #13
    sta $0278
    lda #2
    sta $c6                     // number of keys in it
    ldx #$12
    ldy #$34
    jsr waitkey
    cmp #$41
    Equal()
    lda $c6
    cmp #1
    Equal()
    jsr waitkey
    cmp #13
    Equal()
    jsr GETIN
    cmp #0
    Equal()
    TestInit()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
