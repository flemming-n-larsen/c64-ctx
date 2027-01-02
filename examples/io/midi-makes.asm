// Explained in io/midi.md: Five makes of MIDI cartridge: find out which one is there, and read messages.
BasicUpstart2(start)
//! run: cycles=7000000
//! midi: sequential,passport,datel,namesoft,maplin

.const message = $f8            // status byte and two data bytes

* = $0810
// ---- what is different: the addresses, and how the clock is divided ----
//            Passport  DATEL  Sequential or Namesoft  Maplin
control: .lohifill 4, List().add($de08, $de04, $de00, $df00).get(i)
status:  .lohifill 4, List().add($de08, $de06, $de02, $df00).get(i)
output:  .lohifill 4, List().add($de09, $de05, $de01, $df01).get(i)
input:   .lohifill 4, List().add($de09, $de07, $de03, $df01).get(i)
divide:  .byte $11, $12, $11, $12       // the clock by 16 or by 64; no interrupts

// Use the cartridge X and start it. X is kept.
usemidi: {
    lda control.lo,x
    sta reset
    sta on
    lda control.hi,x
    sta reset+1
    sta on+1
    lda status.lo,x
    sta send.status
    sta receive.status
    lda status.hi,x
    sta send.status+1
    sta receive.status+1
    lda output.lo,x
    sta send.data
    lda output.hi,x
    sta send.data+1
    lda input.lo,x
    sta receive.data
    lda input.hi,x
    sta receive.data+1
    lda #$13
    sta reset: $ffff
    lda divide,x
    sta on: $ffff
    rts
}

// Which cartridge is there? Carry clear: X = its number, and it is ready. Carry set: none.
// Without a cartridge the addresses give any value, so the status must be exactly right, four times.
findmidi: {
    ldx #3
next:
    jsr usemidi
    lda #2                      // ready to send, and no fault
    jsr status4
    bne no
    lda send.data
    sta first
    sta second
    lda send.data+1
    sta first+1
    sta second+1
    lda #$f7                    // the end of a message that never began: nobody does anything
    sta first: $ffff
    nop
    nop
    sta second: $ffff
    lda #0                      // busy with the first, and the second waits
    jsr status4
    bne no
    txa                         // ready again after less than a millisecond
    ldx #0
!:  dex
    bne !-
    tax
    lda #2
    jsr status4
    beq found
no: dex
    bpl next
    sec
    rts
found:
    clc
    rts
}

// Out: Z = 1 when the status is the value in A four times in a row. X is kept.
status4: {
    sta want
    lda send.status
    sta from
    lda send.status+1
    sta from+1
    ldy #4
!:  lda from: $ffff
    and #%01011110              // not what comes in, and not the interrupt
    cmp want: #0
    bne !+
    dey
    bne !-
!:  rts
}

// Send the byte in A. X and Y are kept.
send: {
    pha
!:  lda status: $ffff
    and #%00000010
    beq !-
    pla
    sta data: $ffff
    rts
}

// Get a byte. Carry set: it is in A. Carry clear: nothing has come.
receive: {
    lda status: $ffff
    lsr
    bcc !+
    lda data: $ffff
    sec
!:  rts
}

// Give it every byte that comes, in A. Carry set: a message is complete in `message`.
collect: {
    cmp #$f8
    bcs nothing                 // clock and other single bytes may come anywhere
    cmp #$80
    bcc value
    cmp #$f0
    bcc !+
    lda #0                      // a system message: forget the status byte
!:  sta message
    lda #0
    sta count
nothing:
    clc
    rts
value:
    ldx message
    beq nothing                 // no status byte yet
    ldx count
    sta message+1,x
    lda message
    and #%11100000
    cmp #%11000000              // $C0 to $DF have one data byte
    beq complete
    inx
    cpx #2
    bcs complete
    stx count
    clc
    rts
complete:
    ldx #0                      // the next one may come without a status byte
    stx count
    sec
    rts
count: .byte 0
}

// ---- test ----
// A chord and the end of a note, with status bytes left out, a clock byte in between,
// a program change, and a system message in the middle
stream:
    .byte 5, $90, 60, 100, 64, $f8, 101, 67, 102, $c1, 7, 8, $f0, 1, 2, 3, $f7, 9, 9, $80, 60, 0, 60, 1
stream_end:
messages:                       // what must come out
    .byte $90, 60, 100,  $90, 64, 101,  $90, 67, 102,  $c1, 7, 0,  $c1, 8, 0,  $80, 60, 0,  $80, 60, 1
messages_end:

start:
    TestInit()
    jsr findmidi
    bcc !+
    Fail()
!:  stx found
    lda #$90                    // a note, and nothing comes back
    jsr send
    lda #60
    jsr send
    lda #100
    jsr send
    jsr receive
    bcc !+
    Fail()
!:  ldy #0
    sty out
bytes:
    lda stream,y
    jsr collect
    bcc more
    ldx out
    lda message
    cmp messages,x
    Equal()
    lda message+1
    cmp messages+1,x
    Equal()
    lda message
    and #%11100000
    cmp #%11000000
    beq !+                      // only one data byte
    lda message+2
    cmp messages+2,x
    Equal()
!:  inx
    inx
    inx
    stx out
more:
    iny
    cpy #stream_end - stream
    bne bytes
    lda out
    cmp #messages_end - messages
    Equal()

    lda #<irq                   // which interrupt does it make when it is ready to send?
    sta $0314
    lda #>irq
    sta $0315
    lda #<nmi
    sta $0318
    lda #>nmi
    sta $0319
    ldx found
    lda control.lo,x
    sta on
    sta off
    lda control.hi,x
    sta on+1
    sta off+1
    lda divide,x
    ora #$20
    cli
    sta on: $ffff
    nop
    nop
    nop
    sei
    ldx found
    lda divide,x
    sta off: $ffff
    lda wantedlow,x
    cmp kind
    beq !+
    lda wantedhigh,x
    cmp kind
    Equal()
!:  jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
irq:
    lda #1
    bne !+
nmi:
    pha
    txa
    pha
    tya
    pha
    lda #2
!:  sta kind
    ldx found                   // no more of them
    lda control.lo,x
    sta stop
    lda control.hi,x
    sta stop+1
    lda divide,x
    sta stop: $ffff
    pla
    tay
    pla
    tax
    pla
    rti
found: .byte 0
out:   .byte 0
kind:  .byte 0
wantedlow:  .byte 1, 1, 1, 0    // 1 = IRQ, 2 = NMI, 0 = none
wantedhigh: .byte 1, 1, 2, 0    // Sequential makes an IRQ, Namesoft an NMI

#import "measure.asm"
