// Explained in algorithms/huffman.md: Short codes for what comes often, read with a small tree.
BasicUpstart2(start)
//! run: cycles=7000000

.const bits = $fb               // bits not used yet, then a 1, then zeros

// ---- what is packed: a text in screen codes, at most 64 different characters ----
.var TEXT = "the commodore 64 has one processor and three chips that do the rest of the work. "
.eval TEXT = TEXT + "the picture comes from the vic, the sound from the sid, and two cias look after the keys, the "
.eval TEXT = TEXT + "joysticks, the disk drive and the time. most demos spend nearly all of a frame on waiting for "
.eval TEXT = TEXT + "the right line, and then a few cycles on writing one register at exactly the right moment. "
.eval TEXT = TEXT + "that is why a table with the answers is often better than a clever routine: the table needs "
.eval TEXT = TEXT + "memory, but memory is what is left when the time has run out. text is different. it is read "
.eval TEXT = TEXT + "slowly, one character at a time, and nobody sees how long it took to find the next letter. "
.eval TEXT = TEXT + "here it is worth it to use few bits for the letters that come often, and more for the others."
.const SIZE = TEXT.size()
.const ORDER = "@abcdefghijklmnopqrstuvwxyz[?]?? !?#$%&'()*+,-./0123456789:;<=>?"
.function screencode(c) {
    .for (var i = 0; i < 64; i++) .if (ORDER.charAt(i) == c) .return i
    .error "a character that is not among the 64"
}
.const chars = List()
.for (var i = 0; i < SIZE; i++) .eval chars.add(screencode(TEXT.charAt(i)))

// ---- the tree: join the two rarest again and again ----
.const weight = List()          // entries 0 to 63 are characters, those after them are joints
.const zero = List()            // where a 0 leads
.const one = List()             // where a 1 leads
.const open = List()            // not joined yet
.for (var i = 0; i < 64; i++) {
    .eval weight.add(0)
    .eval zero.add(0)
    .eval one.add(0)
}
.for (var i = 0; i < SIZE; i++) .eval weight.set(chars.get(i), weight.get(chars.get(i)) + 1)
.for (var i = 0; i < 64; i++) .if (weight.get(i) > 0) .eval open.add(i)
.const USED = open.size()
.function rarest() {            // take the rarest out of the list
    .var best = 0
    .for (var i = 1; i < open.size(); i++) .if (weight.get(open.get(i)) < weight.get(open.get(best))) .eval best = i
    .var found = open.get(best)
    .eval open.remove(best)
    .return found
}
.for (var i = 1; i < USED; i++) {
    .var a = rarest()
    .var b = rarest()
    .eval open.add(weight.size())
    .eval weight.add(weight.get(a) + weight.get(b))
    .eval zero.add(a)
    .eval one.add(b)
}

// ---- number the joints from the top, and write down the code of each character ----
.const joints = List().add(weight.size() - 1)
.const codes = Hashtable().put(joints.get(0), "")
.const table = List()
.for (var i = 0; i < joints.size(); i++) {
    .var joint = joints.get(i)
    .for (var bit = 0; bit < 2; bit++) {
        .var to = bit == 0 ? zero.get(joint) : one.get(joint)
        .eval codes.put(to, codes.get(joint) + bit)
        .if (to < 64) .eval table.add($80 + to)
        else {
            .eval table.add(2 * joints.size())
            .eval joints.add(to)
        }
    }
}
.var stream = ""
.var longest = 0
.for (var i = 0; i < SIZE; i++) {
    .eval stream = stream + codes.get(chars.get(i))
    .eval longest = max(longest, codes.get(chars.get(i)).size())
}
.while (mod(stream.size(), 8) != 0) .eval stream = stream + "0"
.const PACKED = stream.size() / 8
.print "characters " + SIZE + ", different " + USED + ", packed " + PACKED + ", tree " + table.size() + ", longest code " + longest
.print "space " + codes.get(32) + ", e " + codes.get(5) + ", x " + codes.get(24)

* = $0900
// Set `character.more` to the packed data and call this first
openbits: {
    lda #$80
    sta bits
    rts
}

// Get the next character. Out: A = 0 to 63. X is changed, Y is kept.
character: {
    ldx #0                      // from the top of the tree
next:
    asl bits
    bne ready
    lda more: $ffff             // only the end mark was left: a new byte
    inc more
    bne !+
    inc more+1
!:  rol                         // carry is 1 here: the new end mark
    sta bits
ready:
    bcc !+
    inx                         // a 1: the second of the two
!:  lda tree,x
    tax
    bpl next                    // below $80: go on from there
    and #$3f                    // a character
    rts
}
character_end:

tree:   .fill table.size(), table.get(i)
packed: .fill PACKED, stream.substring(i * 8, i * 8 + 8).asNumber(2)

// ---- test: every character, with cycles ----
.errorif character_end - character != 32, "size"
.errorif SIZE != 728 || PACKED != 374 || table.size() != 58 || longest != 10, "numbers on the page"
.const at = $fc
wanted: .fill SIZE, chars.get(i)
start:
    TestInit()
    lda #<packed
    sta character.more
    lda #>packed
    sta character.more+1
    jsr openbits
    lda #<wanted
    sta at
    lda #>wanted
    sta at+1
    ldy #0
!:  Timed(character)
    cmp (at),y
    Equal()
    inc at
    bne !+
    inc at+1
!:  lda at
    cmp #<wanted + SIZE
    bne !--
    lda at+1
    cmp #>wanted + SIZE
    bne !--
    Cycles(43, 244)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
