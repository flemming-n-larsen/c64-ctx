// Explained in io/joystick.md: Read a joystick with new presses only, move an object, and keep the keyboard out of it.
BasicUpstart2(start)
//! run: cycles=7000000

* = $0810
// Read the stick in port 2, once per frame.
// Out: now = what is held, new = what was just pressed. Here a 1 means pressed:
// bit 0 up, 1 down, 2 left, 3 right, 4 fire
readstick: {
    lda #$ff                    // no row of the keyboard, or it looks like the stick
    sta $dc00
    lda port: $dc00
    eor #$ff
    and #%00011111
    tax
    eor now                     // what is different ...
    stx now
    and now                     // ... and held now
    sta new
    rts
}
now:    .byte 0
new:    .byte 0

// Move an object with the stick: one pixel in X and Y, up to the edges
move: {
    lda now
    lsr
    bcc !+
    dec y
!:  lsr
    bcc !+
    inc y
!:  lsr
    bcc !+
    dec x
!:  lsr
    bcc !+
    inc x
!:  rts
}
x:      .byte 100
y:      .byte 100

// ---- test ----
start:
    sei
    lda #<fake                  // the test holds the stick
    sta readstick.port
    lda #>fake
    sta readstick.port+1
    ldy #0
steps:
    lda stick,y
    sta fake
    tya
    pha
    jsr readstick
    jsr move
    pla
    tay
    lda now
    cmp held,y
    Equal()
    lda new
    cmp pressed,y
    Equal()
    lda x
    cmp xs,y
    Equal()
    lda y
    cmp ys,y
    Equal()
    iny
    cpy #6
    bne steps

    // port 1: the same lines as the keyboard. What does the KERNAL see?
    ldy #4
keys:
    sty count
    lda #$ff                    // pull a line down, as the stick does
    sta $dc03
    lda lines,y
    sta $dc01
    jsr $ff9f                   // SCNKEY
    lda #0
    sta $dc03
    ldy count
    lda $cb
    cmp key,y
    Equal()
    dey
    bpl keys
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
//             none  fire  fire  up+right right left+down
stick:   .byte $ff,  $ef,  $ef,  $f6,     $f7,  $f9
held:    .byte 0,    $10,  $10,  $09,     $08,  $06
pressed: .byte 0,    $10,  0,    $09,     0,    $06
xs:      .byte 100,  100,  100,  101,     102,  101
ys:      .byte 100,  100,  100,  99,      99,   100
//             up   down left right fire
lines:   .byte $fe, $fd, $fb, $f7, $ef
key:     .byte $40, $39, $32, $3b, $3c
fake:    .byte 0
count:   .byte 0

#import "measure.asm"
