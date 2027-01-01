// Explained in io/keyboard-with-joysticks.md: Keyboard players together with one or two joysticks: safe keys and a tested read routine.
// Two joysticks and a third player on the keyboard, read once per frame.
BasicUpstart2(start)
//! run: cycles=8000000

.const joy1 = $c000             // all three: bit 0 up, 1 down, 2 left, 3 right, 4 fire
.const joy2 = $c001             // a cleared bit means pressed
.const joy3 = $c002
.const row5 = $c003
.const row6 = $c004
.const row7 = $c005

* = $0810
start:
    sei                         // the KERNAL keyboard scan must not run in between
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$ff
    sta $dc02                   // port A: output
    lda #0
    sta $dc03                   // port B: input
frame:
    lda #248
!:  cmp $d012
    bne !-
read:                           //! pal: line=248 cycle=3-9 hits>=100
    lda #$ff                    // no keyboard row selected: only the joysticks answer
    sta $dc00
    lda $dc01
    ora #$e0
    sta joy1
    lda $dc00
    ora #$e0
    sta joy2
    lda #%11011111              // the three keyboard rows no joystick touches
    sta $dc00
    lda $dc01
    sta row5
    lda #%10111111
    sta $dc00
    lda $dc01
    sta row6
    lda #%01111111
    sta $dc00
    lda $dc01
    sta row7
    lda #$ff
    sta joy3
    key(row7, $20)              // C=   fire
    key(row6, $20)              // =    right
    key(row5, $20)              // :    left
    key(row6, $80)              // /    down
    key(row5, $40)              // @    up
done:                           //! pal: line=250 cycle=21-27 hits>=100
!:  lda $d012                   // the game runs here
    cmp #248
    beq !-
    jmp frame

.macro key(row, bit) {          // C = 1 when the key is up
    lda row
    and #bit
    cmp #bit
    rol joy3
}
