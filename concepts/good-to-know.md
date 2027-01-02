---
type: reference
domain: concepts
granularity: atomic
verified: pages
summary: "Short facts for demos and games that save cycles or hours, each with its tested page."
keywords: [good to know, tips, tricks, pitfalls, demo coding, game coding]
---

# Good to know
Short tips for demos and games that save cycles or hours of searching, and some mistakes that are easy to make. Each row links to the tested page that explains it.

## lookup — cycles
| good to know | page |
|---|---|
| Switch the display off only in line 48, and the frame has no bad lines. Sprites are still seen. | [../effects/no-bad-lines.md](../effects/no-bad-lines.md) |
| Text without bad lines: set YSCROLL to the line in cycle 55 of the last line of a row. The row is shown again, and a new character set makes it another text. | [../effects/text-without-bad-lines.md](../effects/text-without-bad-lines.md) |
| Line 48 alone decides if a frame has bad lines. If you switch the display off later, they still come. | [vic-bad-lines.md](vic-bad-lines.md) |
| Use sprites with neighboring numbers: 0–3 cost 11 cycles on a line, but 0, 2, 4, 6 cost 17. | [../sprites/cost.md](../sprites/cost.md) |
| A sprite off the screen costs as much as one in view. Clear its bit in `$D015`. | [../sprites/cost.md](../sprites/cost.md) |
| A sprite with Y 0–55 costs twice on PAL: it starts again 256 lines later. | [../sprites/cost.md](../sprites/cost.md) |
| A loop gets slower when its branch goes to another page, for example because code above it grew. Let the assembler check it. | [../optimization/speed.md](../optimization/speed.md) |
| Copying 1,024 bytes in whole pages is faster than 1,000 bytes across pages. | [../optimization/speed.md](../optimization/speed.md) |
| A loop does not get faster in zero page. Only data and code that changes itself do. | [../optimization/advanced.md](../optimization/advanced.md) |
| If you use a pointer in zero page, each byte costs 1 cycle more than with an address written into the instruction. | [../optimization/self-modifying-code.md](../optimization/self-modifying-code.md) |
| X = X + 8 takes 4 cycles with an undocumented opcode, and 8 without. | [../optimization/secret-opcodes.md](../optimization/secret-opcodes.md) |
| The KERNAL takes almost two frames to clear the screen. Your own loop takes a quarter of one. | [../optimization/speed.md](../optimization/speed.md) |
| The VIC-II reads color RAM on bad lines only. You can rewrite all of it in the lines between, even twice per character row. | [../display-modes/hcb.md](../display-modes/hcb.md) |
| On a bad line with 8 sprites, the CPU has 1 cycle left on PAL. Start the bad line late, at column 12, and it has 16. | [../display-modes/shfli.md](../display-modes/shfli.md) |
| `LDA #` + `STA` takes 6 cycles, and the beam draws 48 pixels meanwhile: one double-wide sprite. Six sprites can get new colors on one line. | [../display-modes/nufli.md](../display-modes/nufli.md) |
| Leave out sprite 0: with sprites 1–6 the CPU gets cycles 55–56 right after a bad line, before the sprites are read. With 0–5 it gets them only after the sprites. The total is the same. | [../sprites/cost.md](../sprites/cost.md) |
| Every screen matrix has its own sprite pointers, so one write to `$D018` changes all eight. | [../display-modes/sh.md](../display-modes/sh.md) |
| If you multiply many numbers by the same number, use a table of squares. All but the first multiplication then take 20–24 cycles. | [../math/multiply.md](../math/multiply.md) |
| Dividing by 10 takes 30 cycles with shifts. A general 8-bit division takes 168–200. | [../math/divide.md](../math/divide.md) |
| The direction to a point (atan2) takes 47–89 cycles with logarithm tables. | [../math/trig.md](../math/trig.md) |
| One sine from the BASIC ROM takes more than a whole PAL frame. Make a table. | [../math/float.md](../math/float.md) |
| In BASIC, `POKE P,0` is more than twice as fast as `POKE 1024,0`: numbers in the program are read digit by digit every time. | [../basic/program-structure.md](../basic/program-structure.md) |
| A BASIC program with 500 short strings can stand still for 22 seconds, when memory is full or at `FRE(0)`. Twice as many strings take four times as long. | [../basic/variables.md](../basic/variables.md) |
| `JMP (table)` with the number written into its address is the fastest way through a table to one of 128 routines: 11 cycles. | [../tasks/dispatch.md](../tasks/dispatch.md) |
| A list of addresses in the stack runs one routine after the other, with only the 6 cycles of `RTS` between them. | [../tasks/dispatch.md](../tasks/dispatch.md) |
| The matrix for a turn around three axes needs no multiplication: products of sines are sums of sines. It takes 1,300 cycles for each object and picture. | [../algorithms/3d-matrix.md](../algorithms/3d-matrix.md) |
| With one color for each tile of 4 × 4 characters, a step of the scrolling changes only one column or row of colors in four. A new screen in every frame is then possible, 8 pixels per frame. | [../game/scroll-tiles.md](../game/scroll-tiles.md) |
| A split between bitmap and text needs no stable raster: 18 cycles are free for the stores, and three of them need 8. | [../irq/screen-split.md](../irq/screen-split.md) |
| `$D018` or `$DD00` one cycle too late in a split spoils the whole row. `$D011` and `$D016` spoil one line. | [../irq/screen-split.md](../irq/screen-split.md) |
| Keep map positions with the tile in the high byte. You then find the tile under an object in 26 cycles instead of 93. | [../game/positions.md](../game/positions.md) |
| A whole background can move at its own speed behind a level for 17 raster lines per frame: change the 16 characters it is made of, not the screen. | [../effects/parallax-chars.md](../effects/parallax-chars.md) |
| Copying a whole screen takes over half a PAL frame. Change `$D018` instead. | [../tasks/memory-move.md](../tasks/memory-move.md) |
| A bad line that is ended when `STA $D011` starts in cycle 0–7 costs nothing, and takes a whole text row away. One cycle later there are wrong pixels, two later the CPU stops. | [../effects/line-crunch.md](../effects/line-crunch.md) |
| The garbage line of VSP fits on line 50, under the border: no line of the picture is lost. | [../effects/dma-delay.md](../effects/dma-delay.md) |
| A bitmap has exactly the 1,024 cells that the VIC-II counts, so it can scroll for ever in all directions. Only the new row and column are drawn. | [../effects/agsp.md](../effects/agsp.md) |
| Color RAM can be rewritten in one frame while the screen scrolls: start below the picture and go down row by row. The beam does not catch up. | [../game/scrolling.md](../game/scrolling.md) |
| The KERNAL loads about 400 bytes per second: a Koala picture takes 24–27 seconds. | [../tasks/load-save-file.md](../tasks/load-save-file.md) |
| One address makes every `LOAD` fast, also in BASIC: put your own routine in `$0330`, and hand over to the old address what it cannot do. | [../drive/fast-load.md](../drive/fast-load.md) |
| With a fast loader the disk is the slow part. Of 94 milliseconds for a sector, only 35 go to the transfer. | [../drive/irq-loader.md](../drive/irq-loader.md) |
| Sectors closer together do not load faster with every loader. With a distance of 9 instead of 10, ours takes over 50 % longer, because each sector has just gone by. | [../drive/irq-loader.md](../drive/irq-loader.md) |
| The best distance between the sectors of a file depends on your effect. With the distance the DOS uses, 10, a small effect doubles the loading time; with 13 it does not. | [../drive/load-picture.md](../drive/load-picture.md) |
| Unpacking can be free. The C64 waits for the disk most of the time, and a picture of 10 KB, unpacked while it loaded, was ready as soon as its packed file alone: 209 frames instead of 324. | [../drive/load-unpack.md](../drive/load-unpack.md) |
| A picture of 10 KB can come from a 1541 in 0.8 seconds, unpacked, while your interrupts run. With Spindle it took 38 frames, and 68 when an effect used half of each frame. | [../drive/load-unpack.md](../drive/load-unpack.md) |
| A new picture can take over color RAM between two frames: start in the middle of the old frame and stay behind the beam. That leaves time enough on NTSC too. | [../drive/load-picture.md](../drive/load-picture.md) |
| Put the files of a demo close to track 18. The loader reads the directory there for each file, and a small part was in memory 50 frames sooner from track 17 than from track 1. Kick Assembler fills a disk from track 1. | [../drive/direct-load.md](../drive/direct-load.md) |
| Looking up the name can take longer than loading the file. A file of one block on track 2 took 84 frames by name and 12 by track and sector. | [../drive/direct-load.md](../drive/direct-load.md) |
| `LOAD"*",8,1` goes past `DEL` lines to the first program. So PETSCII art can stand above the program in the directory. | [../drive/directory-art.md](../drive/directory-art.md) |
| `LOAD` of the KERNAL never comes back when eight sprites are on the screen. Turn them off first, or use a loader that does not count cycles. | [../drive/load-picture.md](../drive/load-picture.md) |
| Let the C64 change ATN for each pair of bits. Then bad lines, sprites and interrupts do no harm while loading. | [../drive/fast-transfer.md](../drive/fast-transfer.md) |
| A fast loader that works on PAL can fail on NTSC: the C64 is 4 % faster there, the drive is not. | [../drive/fast-transfer.md](../drive/fast-transfer.md) |
| Kick Assembler gives no warning when it cuts a number that is too big: `lda #256` becomes `lda #0`. Check with `.errorif`. | [../asm/kickassembler.md](../asm/kickassembler.md) |
| `.text` in Kick Assembler makes screen codes. For `CHROUT` and file names, use `.encoding "petscii_upper"`. | [../asm/kickassembler.md](../asm/kickassembler.md) |
| Define your zero page labels above the code. Each use of one that is defined below costs one more byte and one more cycle. | [../asm/kickassembler.md](../asm/kickassembler.md) |
| `<address + 1` means something else in ca65 than in Kick Assembler and ACME. | [../asm/rosetta.md](../asm/rosetta.md) |
| For data from disk, small size counts more than fast unpacking. 750 bytes less save half a second with a fast loader, and two with the KERNAL. Exomizer is the exception: its last 1 % costs more than it saves. | [../algorithms/packers.md](../algorithms/packers.md) |
| Two commands of the VICE monitor time a piece of code without changing it: `sw reset` and `sw`. | [../toolchains/vice.md](../toolchains/vice.md) |
| The VIC bank can be changed with `$DD02` alone. Then a loader can write whole bytes to `$DD00`, and the picture stays. | [../io/cia2.md](../io/cia2.md) |
| When you read color RAM, the upper half of the byte is rubbish from the byte the VIC-II has just read. Use `AND #$0F`. | [../io/color-ram.md](../io/color-ram.md) |
| A timer set to n ends every n + 1 cycles. | [../io/cia1.md](../io/cia1.md) |
| The clock of the CIA runs at the wrong speed in Europe until bit 7 of `$DC0E` is set. | [../io/cia1.md](../io/cia1.md) |
| Reading `$DC0D` clears all events, also those you did not ask for. | [../io/cia1.md](../io/cia1.md) |
| With a 16 KB cartridge, `$01` = `$31` gives RAM at `$D000` and not the character ROM. | [cartridge-modes.md](cartridge-modes.md) |
| The mouse needs its port chosen for 1.6 milliseconds before the value is right, and the KERNAL changes the port in every interrupt. | [../io/mouse-1351.md](../io/mouse-1351.md) |
| A REU copies one byte per cycle, also below the picture: the whole screen with its colors takes 50 raster lines. The CPU and its interrupts stand still meanwhile. | [../io/reu.md](../io/reu.md) |
| `INC $D019` clears the waiting interrupt: `INC` writes the old value back first. 6 cycles, and no register is used. | [../cpu/6502/addressing-modes.md](../cpu/6502/addressing-modes.md) |
| `STA $xxxx,X` takes 5 cycles even inside a page; `LDA $xxxx,X` takes 4, and 5 into the next page. Keep tables inside a page. | [../cpu/6502/addressing-modes.md](../cpu/6502/addressing-modes.md) |
| An interrupt does not clear decimal mode. If the main program uses `SED`, a handler that adds needs `CLD`. | [../cpu/6502/registers-flags.md](../cpu/6502/registers-flags.md) |
| `CHROUT` changes no register, and `CHRIN` and `ACPTR` only change A. X and Y can count in the loop. The manual says otherwise. | [../kernal/registers.md](../kernal/registers.md) |
| The KERNAL interrupt takes about 220 cycles, but 1750 while a key is held down. That is 28 raster lines, so an effect can tremble when somebody presses a key. | [../kernal/time-irq.md](../kernal/time-irq.md) |
| The KERNAL clock `$A2` counts 60 per second on PAL too, since a CIA timer drives it. | [../kernal/time-irq.md](../kernal/time-irq.md) |
| `OPEN` does not tell you when a file is missing. Ask the drive through channel 15. | [../kernal/file-io.md](../kernal/file-io.md) |
| `DEC $01` switches from `$35` to `$34`, and `INC $01` back: 5 cycles, and no register is used. Good for writing to the RAM under the I/O chips. | [../io/processor-port.md](../io/processor-port.md) |
| `$02A7`–`$02FF` and, without a tape recorder, `$033C`–`$03FB` are free. Each can hold one or more sprites in the first VIC bank. | [../memory/map.md](../memory/map.md) |
| Without a cartridge, a read of `$DE00` gives the byte the VIC-II reads in the same cycle. | [../memory/map.md](../memory/map.md) |
| Noise mixed with another waveform can silence the noise of that voice for good. Only a long TEST brings it back: 3 frames on a 6581 in VICE, and up to 10 seconds on an 8580. | [../sid/noise.md](../sid/noise.md) |
| Hard restart needs two frames, and you must write GATE before the envelope. In the usual order a note with attack 0 can still come 33 ms late. | [../music/hard-restart.md](../music/hard-restart.md) |
| Filter cutoff 0 is nearly silent on an 8580, but lets 360 Hz through on a 6581. The same value is another frequency on each. | [../sid/filter-sweep.md](../sid/filter-sweep.md) |
| `$D418` gives more than 16 levels: with two voices through the filter, its upper bits make samples as good as about 6 bits. | [../sid/samples-volume-table.md](../sid/samples-volume-table.md) |
| Samples on an 8580 are 5 times louder when the three voices stand still with control `$49` and sustain 15. | [../sid/digi-samples.md](../sid/digi-samples.md) |
| A new disk in the drive has another ID, and every read fails with error 11 until the drive has made a search, job `$B0`. | [../effects/two-disks.md](../effects/two-disks.md) |
| Calculate the music some frames ahead and put the SID values in a queue: then the effect only has to leave 193 cycles per frame, the same each time. | [../music/tight-time.md](../music/tight-time.md) |
| A font of 16 × 16 pixels needs no file: the letters in the ROM, doubled and with round corners, take 11 frames to make. | [../effects/big-letters.md](../effects/big-letters.md) |
| When an effect uses the border, let the main program count while it waits. The lowest count of all frames, times 8 cycles, is the time you have left. | [../toolchains/raster-time.md](../toolchains/raster-time.md) |
| With `-debugcart`, a write to `$D7FF` ends VICE with that value as exit code. So a script can read the result of a test. | [../toolchains/self-testing.md](../toolchains/self-testing.md) |
| One SID voice can play samples with 8 bits: the sample sets how fast the oscillator climbs in 112 cycles. | [../sid/samples-8bit.md](../sid/samples-8bit.md) |
| An NMI that runs so long that it reads `$DD0D` after the next timer underflow loses that next NMI. A bad line alone can add 43 cycles. | [../sid/samples-8bit.md](../sid/samples-8bit.md) |
| Reading a SID register that cannot be read gives the last value written to any of them. It looks right in a test, but it is not. | [../sid/registers.md](../sid/registers.md) |
| Three of four mixed waveforms are silent on a 6581 and not on an 8580. | [../sid/waveforms.md](../sid/waveforms.md) |
| One table of n² / 256 multiplies two signed bytes in 10–12 cycles when one of them stays the same: 8 corners of a cube turn in 2050 cycles. | [../algorithms/3d-math.md](../algorithms/3d-math.md) |
| `x² − y²` and `2xy` need no multiplication: 2xy = (x + y)² − x² − y², so a table of squares gives both. | [../effects/fractals.md](../effects/fractals.md) |
| With code written for each object, a fixed number stands in an address. Place × size then takes 10 cycles, and a 3D dot about 70. | [../effects/3d-dots.md](../effects/3d-dots.md) |
| x without its lowest 3 bits is already the distance to the right byte in a bitmap. So a pixel takes 40 cycles, with no multiplication. | [../graphics/plot.md](../graphics/plot.md) |
| n² / 4 grows by n / 2 in each step: 2048 bytes of multiplication tables come from 84 bytes of code in 1.5 frames. | [../math/make-tables.md](../math/make-tables.md) |
| `SAVE` over a file that exists saves nothing, and reports no error. Only the drive knows: status 63. | [../game/hiscore-names.md](../game/hiscore-names.md) |
| Game logic in every second frame looks as smooth as in every frame: show the objects halfway in the frames between, with one `ADC` and one `ROR`. | [../game/half-rate.md](../game/half-rate.md) |
| `CLI` inside an interrupt lets long work run while color splits stay in place. | [../irq/nested.md](../irq/nested.md) |
| For a fair random number, mask a random byte with `AND` and throw it away when it is too large. The remainder of a division is not fair. | [../algorithms/rng.md](../algorithms/rng.md) |
| When LZ packing copies from one byte back, it works as RLE. You can unpack a packed file over itself with a few bytes of space. | [../algorithms/compression.md](../algorithms/compression.md) |

## lookup — picture
| good to know | page |
|---|---|
| The 16 colors have 9 brightness levels. Two colors on the same level blend well and contrast badly. | [../colors/luma-clusters.md](../colors/luma-clusters.md) |
| On the 8565 in newer C64s, each write to a color register that is being drawn shows one light gray pixel, also when the color stays the same. | [../vic/gray-dots.md](../vic/gray-dots.md) |
| In multicolor, pair `01` counts as background: sprites go in front of it and do not collide with it. | [../sprites/collisions.md](../sprites/collisions.md) |
| Make the bad line before cycle 12 instead of after cycle 14, and the FLI bug is gone: all 40 columns are right. But each line then shows the top line of the same row. | [../effects/fpp.md](../effects/fpp.md) |
| A loop where every line is a bad line before cycle 12 puts itself right. A plain interrupt is enough, without a stable raster. | [../effects/fpp.md](../effects/fpp.md) |
| One byte can go to both `$D018` and `$DD00`: they use different bits. That chooses between 16 color matrices for one load per line. | [../effects/line-plasma.md](../effects/line-plasma.md) |
| In the FLI bug area, the opcode of the next instruction sets the third color. | [../display-modes/fli-background.md](../display-modes/fli-background.md) |
| Two multicolor pictures in turn, half a pixel apart, give 320 steps across the picture and more colors, for two writes per frame. | [../display-modes/interlace.md](../display-modes/interlace.md) |
| Use two screens with the same text and different sprite pointers. One store to `$D018` then changes all pointers at once, in any cycle of the last sprite line. | [../sprites/behind-text.md](../sprites/behind-text.md) |
| Draw only the edges of an object, and EOR each byte with the one above: all sides are filled at the same time. | [../effects/filled-3d.md](../effects/filled-3d.md) |
| In a wave, 15 sprite letters side by side need only 8 hardware sprites, as long as no line meets more than 8 of them. | [../effects/sprite-wave.md](../effects/sprite-wave.md) |
| A wave in a table of 256 steps that ends where it starts costs nothing per frame: begin at another X. | [../effects/bent-picture.md](../effects/bent-picture.md) |
| A sprite behind the picture hides sprites with higher numbers, also where the picture covers it. | [../sprites/priority.md](../sprites/priority.md) |
| A sprite in the background color is an invisible mask: other sprites rise from nowhere. Behind the picture, a mask lets an object fly through a frame. | [../sprites/masking.md](../sprites/masking.md) |
| Four hardware sprites can make one large object of any height. Change the pointers on the last line of each row. | [../sprites/big-objects.md](../sprites/big-objects.md) |
| A sprite row that starts on a bad line cannot get its pointers in time. Change them 1–2 lines early, and store the end of the old row in the new images. | [../sprites/giant-object.md](../sprites/giant-object.md) |
| Eight double-wide sprites cover the whole visible PAL width, 384 pixels. | [../sprites/full-screen.md](../sprites/full-screen.md) |
| Eight sprites over text cannot go out over the side borders. Without bad lines they can, in all corners. | [../sprites/giant-object-borders.md](../sprites/giant-object-borders.md) |
| Text and open side borders together leave room for four sprites, and never sprite 0: it takes the cycle that opens the border on a bad line. | [../sprites/open-sides-over-text.md](../sprites/open-sides-over-text.md) |
| On PAL, sprite X goes from 503 to 0 without a jump: objects leave on the right and come in on the left with no special case. | [../sprites/layers.md](../sprites/layers.md) |
| Sprites collide under the closed border too. | [../sprites/collisions.md](../sprites/collisions.md) |

## lookup — pitfalls
| good to know | page |
|---|---|
| For an interrupt on the other side of line 255, write bit 7 of `$D011` before `$D012`. The other way around, an extra interrupt can come on a wrong line. | [../effects/basic-start.md](../effects/basic-start.md) |
| Draw the text screen as a bitmap with the letters of the character ROM, and nobody can see the change. Then every pixel can move. | [../effects/basic-start.md](../effects/basic-start.md) |
| A letter can become a sprite without anybody seeing it: the same eight bytes, x = 24 + 8 × column, y = 50 + 8 × row, and both changes below the picture. | [../effects/fireworks.md](../effects/fireworks.md) |
| `$D012` has the low 8 bits only: 46 also matches line 302. Check bit 7 of `$D011` too. | [../effects/no-bad-lines.md](../effects/no-bad-lines.md) |
| To measure without bad lines, switch the display off and wait for the next frame. The current one keeps its bad lines. | [../optimization/speed.md](../optimization/speed.md) |
| `CMP` changes the carry. Between the two halves of a 16-bit addition or subtraction it gives wrong results. | [../optimization/advanced.md](../optimization/advanced.md) |
| When you use many `ADC` in a row and the sum passes 255, the carry adds 1 to the next one. | [../optimization/self-modifying-code.md](../optimization/self-modifying-code.md) |
| Decimal mode (`SED`) stays on in interrupts too: 9 + 1 becomes `$10` there. | [../optimization/secret-opcodes.md](../optimization/secret-opcodes.md) |
| `SEI` does not stop RESTORE. A CIA 2 timer can. | [../irq/nmi.md](../irq/nmi.md) |
| With `$01` = `$34`, a tune that writes to `$D400` writes into RAM. You can read its values there, change some, and send them to the SID: sound effects over any tune. | [../music/sound-effects.md](../music/sound-effects.md) |
| VSP crashes some C64s. Only bytes at addresses ending in `7` or `F` are damaged. `-VICIIvspbug` in VICE shows if your program survives. `$FFFF`, the high byte of the interrupt vector, is such an address, and so is one of each eight bytes of the stack. | [../effects/dma-delay.md](../effects/dma-delay.md) |
| Bank 1 and bank 3 have no character ROM. | [../vic/memory-and-banking.md](../vic/memory-and-banking.md) |

## verification
- Covers: this page measures nothing itself. Every row links to a tested page, and `scripts/audit.ps1` checks that it does.

## links
- all effects: [../effects/README.md](../effects/README.md)
- all sprite pages: [../sprites/README.md](../sprites/README.md)

## sources
- the tested pages in the tables above, for example [vic-bad-lines.md](vic-bad-lines.md)
