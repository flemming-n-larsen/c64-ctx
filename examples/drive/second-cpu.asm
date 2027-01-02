// Explained in drive/second-cpu.md: The C64 and the 1541 calculate one picture together, each from its own end.
BasicUpstart2(start)
//! run: cycles=28000000
//! disk: empty

.const SECOND = $ff93           // KERNAL calls for the serial bus
.const CIOUT  = $ffa8
.const UNLSN  = $ffae
.const LISTEN = $ffb1
.const from   = $fb
.const DRIVE  = $0300           // where the program goes in the drive

.const ROWS = 22
.const COLUMNS = 40
.const STEP = 24                // 256 = 1.0
.const colors = $d800
.const alone = $4000            // the picture as the C64 makes it without help
.const shared = $4400

// The same code for both CPUs. setrow: A = row. point: A = 0 to 15 for the next point of the row.
.macro Engine() {
setrow:
    asl
    tax
    lda rows,x
    sta cy
    lda rows+1,x
    sta cy+1
    lda #<(-640)
    sta cx
    lda #>(-640)
    sta cx+1
    rts
point:                          // z = z * z + c, until it is far away
    lda #0
    sta zx
    sta zx+1
    sta zy
    sta zy+1
    lda #15
    sta n
next:
    ldx #2
!:  lda zx-1,x
    sta a-1,x
    sta b-1,x
    dex
    bne !-
    jsr multiply
    sta xx
    sty xx+1
    ldx #2
!:  lda zy-1,x
    sta a-1,x
    sta b-1,x
    dex
    bne !-
    jsr multiply
    sta yy
    sty yy+1
    clc
    adc xx
    tya
    adc xx+1
    cmp #4
    bcs out
    ldx #2
!:  lda zx-1,x
    sta a-1,x
    lda zy-1,x
    sta b-1,x
    dex
    bne !-
    jsr multiply                // zy = 2 * zx * zy + cy
    asl
    sta zy
    tya
    rol
    sta zy+1
    clc
    lda zy
    adc cy
    sta zy
    lda zy+1
    adc cy+1
    sta zy+1
    sec                         // zx = zx * zx - zy * zy + cx
    lda xx
    sbc yy
    sta zx
    lda xx+1
    sbc yy+1
    sta zx+1
    clc
    lda zx
    adc cx
    sta zx
    lda zx+1
    adc cx+1
    sta zx+1
    dec n
    beq out
    jmp next
out:
    clc
    lda cx
    adc #STEP
    sta cx
    bcc !+
    inc cx+1
!:  lda n
    rts

multiply: {                     // A and Y = a * b / 256, with sign. Ready as soon as b is empty
    lda a+1
    eor b+1
    php
    lda a+1
    bpl !+
    sec
    lda #0
    sbc a
    sta a
    lda #0
    sbc a+1
    sta a+1
!:  lda b+1
    bpl !+
    sec
    lda #0
    sbc b
    sta b
    lda #0
    sbc b+1
    sta b+1
!:  lda #0
    sta a+2
    sta p
    sta p+1
    sta p+2
    beq test
loop:
    lsr b+1
    ror b
    bcc !+
    clc
    lda p
    adc a
    sta p
    lda p+1
    adc a+1
    sta p+1
    lda p+2
    adc a+2
    sta p+2
!:  asl a
    rol a+1
    rol a+2
test:
    lda b
    ora b+1
    bne loop
    plp
    bmi negative
    lda p+1
    ldy p+2
    rts
negative:
    sec
    lda #0
    sbc p+1
    tax
    lda #0
    sbc p+2
    tay
    txa
    rts
p:  .fill 3, 0
}
a:  .fill 3, 0
b:  .word 0
zx: .word 0
zy: .word 0
xx: .word 0
yy: .word 0
cx: .word 0
cy: .word 0
n:  .byte 0
rows: .fillword ROWS, (i * STEP - (ROWS - 1) * STEP / 2) & $ffff
}

.macro Save(target) {
    ldx #220
!:  .for (var i = 0; i < 4; i++) {
        lda colors - 1 + i * 220,x
        and #15
        sta target - 1 + i * 220,x
    }
    dex
    bne !-
}

* = $0900 "C64"
engine: Engine()

start:
    lda #0
    sta $d020
    sta $d021
    jsr $e544                   // clear the screen
    ldx #0
    lda #$a0                    // full characters: only the colors count
!:  sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $0400 + ROWS * COLUMNS - 256,x
    inx
    bne !-
    jsr upload
    sei
    lda $dd00
    and #%00000011              // the bank of the VIC-II, and no line pulled down
    sta idle

    jsr clear
    jsr clockstart
    lda #ROWS                   // once without help
    sta below
    jsr ownrows
    jsr clockstop
    sta time_alone
    stx time_alone+1
    Save(alone)

    jsr clear
    jsr execute                 // and once with the drive
    sei
    jsr clockstart
    lda #ROWS
    sta below
    lda #1
    sta helped
    jsr ownrows
wait:                           // the drive has the row that is left
    lda top
    cmp below
    beq done
    bit $dd00
    bmi wait
    jsr fetch
    jmp wait
done:
    jsr clockstop
    sta time_shared
    stx time_shared+1
    Save(shared)

    ldx #0                      // both pictures are the same
!:  .for (var i = 0; i < 4; i++) {
        lda alone + i * 220,x
        cmp shared + i * 220,x
        bne wrong
    }
    inx
    cpx #220
    bne !-
    lda time_alone              // and the second took less than 5/8 of the time
    sta from
    lda time_alone+1
    sta from+1
    asl from                    // alone * 5
    rol from+1
    asl from
    rol from+1
    clc
    lda from
    adc time_alone
    sta from
    lda from+1
    adc time_alone+1
    sta from+1
    ldx #3                      // shared * 8
!:  asl time_shared
    rol time_shared+1
    dex
    bne !-
    lda time_shared
    cmp from
    lda time_shared+1
    sbc from+1
    bcc right
wrong:
    lda #2
    sta $d020
    jmp *
right:
    lda #252
!:  cmp $d012
    beq !-
!:  cmp $d012
    bne !-
passed:                         //! pal: line=252 hits>=100
    nop
    //! image: pal=ccccbe6db22aa748
    //! picture: images/second-cpu.png
    jmp right

// The rows from the top, until they meet those that the drive has made from the bottom
ownrows: {
    lda #0
    sta top
row:
    lda top
    jsr engine.setrow
    lda top
    jsr rowaddress
    lda target
    sta to
    lda target+1
    sta to+1
    lda #0
    sta column
next:
    lda helped
    beq !+
    bit $dd00                   // DATA down: the drive has a row
    bmi !+
    jsr fetch
!:  jsr engine.point
    tay
    lda palette,y
    ldx column
    sta to: $ffff,x
    inx
    stx column
    cpx #COLUMNS
    bne next
    inc top
    lda top
    clc
    adc helped                  // the drive is working on the row above its last one
    cmp below
    bcc row
    rts
column: .byte 0
}
top:    .byte 0                 // first row that the C64 has not made
below:  .byte 0                 // first row that the drive has made
helped: .byte 0

// Get a row from the drive. Each change of CLOCK asks for one bit. The C64 may be late, never too early.
fetch: {
    dec below
    lda below
    jsr rowaddress
    lda target
    sta to
    lda target+1
    sta to+1
    ldx #0
next:
    jsr bit2
    jsr bit2
    ldy value
    lda palette,y
    sta to: $ffff,x
    inx
    cpx #COLUMNS
    bne next
    lda idle
    ora #%00010000              // CLOCK down: the drive lets go of DATA
    sta $dd00
    ldy below
    dey
    cpy top
    bne more
    ora #%00100000              // DATA down: no more rows are needed
    sta $dd00
more:
    jsr pause
    and #%11101111              // CLOCK up
    sta $dd00
    jsr pause
    jsr pause
    lda idle
    sta $dd00
    rts

bit2:                           // two bits into value, the lowest first
    lda idle
    ora #%00010000
    jsr one
    lda idle
one:
    sta $dd00
    jsr pause
    lda $dd00
    eor #%10000000
    asl
    ror value4
    lda value4
    lsr
    lsr
    lsr
    lsr
    sta value
    rts
value:  .byte 0
value4: .byte 0
}
pause:                          // 58 cycles with the JSR. A is kept
    ldy #9
!:  dey
    bne !-
    rts
idle: .byte 0

rowaddress: {                   // target = color RAM for row A
    tax
    lda low,x
    sta target
    lda high,x
    sta target+1
    rts
low:  .fill ROWS, <(colors + i * COLUMNS)
high: .fill ROWS, >(colors + i * COLUMNS)
}
target: .word 0

clear: {
    ldx #220
    lda #0
!:  .for (var i = 0; i < 4; i++) sta colors - 1 + i * 220,x
    dex
    bne !-
    rts
}
// Count frames: timer A runs through one frame, and timer B counts how often
clockstart:
    lda #<(19656 - 1)
    sta $dd04
    lda #>(19656 - 1)
    sta $dd05
    lda #$ff
    sta $dd06
    sta $dd07
    lda #%01010001
    sta $dd0f
    lda #%00010001
    sta $dd0e
    rts
clockstop:
    lda #0
    sta $dd0e
    sec
    lda #$ff
    sbc $dd06
    pha
    lda #$ff
    sbc $dd07
    tax
    pla
    rts
time_alone:  .word 0
time_shared: .word 0
palette: .byte 0, 1, 7, 15, 10, 12, 8, 4, 2, 11, 9, 6, 6, 11, 11, 0

// Copy the program to the drive, 32 bytes at a time
upload: {
    lda #<code
    sta from
    lda #>code
    sta from+1
    lda #(code_end - code + 31) / 32
    sta left
next:
    ldx #<mw
    ldy #>mw
    lda #6
    jsr command
    ldy #0
!:  lda (from),y
    jsr CIOUT
    iny
    cpy #32
    bne !-
    jsr UNLSN
    lda from
    clc
    adc #32
    sta from
    bcc !+
    inc from+1
!:  lda mw + 3
    clc
    adc #32
    sta mw + 3
    bcc !+
    inc mw + 4
!:  dec left
    bne next
    rts
left: .byte 0
mw:   .byte 'M', '-', 'W', <DRIVE, >DRIVE, 32
}
execute: {
    ldx #<me
    ldy #>me
    lda #5
    jsr command
    jmp UNLSN
me: .byte 'M', '-', 'E', <main, >main
}
command: {                      // send A bytes from X/Y to the command channel
    stx bytes
    sty bytes+1
    sta length
    lda #0
    sta $90
    lda #8
    jsr LISTEN
    lda #$6f
    jsr SECOND
    ldx #0
!:  lda bytes: $ffff,x
    jsr CIOUT
    inx
    cpx length: #0
    bne !-
    rts
}

// ---- the program in the drive ----
code:
.pseudopc DRIVE {
drive: Engine()
main:
    sei
    lda #ROWS - 1               // from the bottom up
    sta row
nextrow:
    lda row
    jsr drive.setrow
    ldx #0
!:  stx column
    jsr drive.point
    ldx column
    sta line,x
    inx
    cpx #COLUMNS
    bne !-
    lda #%00000010              // DATA down: a row is ready
    sta $1800
    ldx #0
send:
    lda line,x
    sta value
    ldy #2
bits:
    lda #%00000100
!:  bit $1800                   // until CLOCK goes down
    beq !-
    lda #0
    lsr value
    rol
    asl
    sta $1800
    lda #%00000100
!:  bit $1800                   // until it goes up
    bne !-
    lda #0
    lsr value
    rol
    asl
    sta $1800
    dey
    bne bits
    inx
    cpx #COLUMNS
    bne send
    lda #%00000100
!:  bit $1800
    beq !-
    lda #0
    sta $1800
    lda #%00000100
!:  bit $1800
    bne !-
    dec row
    lda $1800                   // is DATA down now? Then the C64 has all it needs
    lsr
    bcc nextrow
    rts                         // back to the DOS
row:    .byte 0
column: .byte 0
value:  .byte 0
line:   .fill COLUMNS, 0
}
code_end:
