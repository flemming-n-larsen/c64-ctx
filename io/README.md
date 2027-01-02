---
type: index
domain: io
source: c64ref
---

# Chips and ports
Everything the CPU reaches through addresses from `$D000` to `$DFFF`: the video chip, the sound chip, the two CIA chips and color RAM. The folder also covers what you plug into the machine, such as joysticks, mice, MIDI and disk drives.

The I/O chips share their addresses with RAM. What you see there depends on the [processor port](processor-port.md).

## pages
### The chips
| topic | page | what you get |
|---|---|---|
| Registers of the video chip VIC-II | [vic-ii.md](vic-ii.md) | Screen, sprites, raster line and interrupts; the light pen is at `$D013` and `$D014` |
| More about the VIC-II | [vic](../vic/README.md) | Timing, banks and modes |
| Sprites | [sprites](../sprites/README.md) | From the first sprite to large effects |
| Registers of the sound chip SID | [sid/registers.md](../sid/registers.md) | More in [../sid/README.md](../sid/README.md) |
| CIA 1 | [cia1.md](cia1.md) | Timers, clock, interrupts; stopwatch and clock code |
| CIA 2 | [cia2.md](cia2.md) | VIC bank and serial lines in `$DD00`; two ways to change the bank |
| Color RAM | [color-ram.md](color-ram.md) | Four bits per character; a read needs `AND #$0F` |
| The port at `$00` and `$01` | [processor-port.md](processor-port.md) | Decides what the CPU sees at `$A000`, `$D000` and `$E000` |

### Joystick, keyboard and more
| topic | page | what you get |
|---|---|---|
| Joystick | [joystick.md](joystick.md) | Find new presses, move an object, and keep the keyboard out of it |
| Keyboard players together with one or two joysticks | [keyboard-with-joysticks.md](keyboard-with-joysticks.md) | Keys that are safe to use |
| Keyboard | [tasks/read-keyboard.md](../tasks/read-keyboard.md) | The matrix: [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md) |
| Mouse, paddles and KoalaPad | [mouse-1351.md](mouse-1351.md) | Port choice, movement from the counter, buttons |
| REU, the memory expansion | [reu.md](reu.md) | One byte per cycle; its size; a large world with free colors |
| MIDI | [midi.md](midi.md) | Five makes of cartridge: find out which one is there, send, receive messages |

### Disk
| topic | page | what you get |
|---|---|---|
| Layout of a disk | [disk-formats.md](disk-formats.md) | Sectors, directory, D64/D71/D81; read any sector |
| PRG, P00, T64, TAP and other files | [file-formats.md](file-formats.md) | Byte by byte, and a program that converts them |
| Disk and tape with the KERNAL | [kernal/file-io.md](../kernal/file-io.md) | Commands to the drive: [../kernal/serial-bus.md](../kernal/serial-bus.md) |
| Fast loaders | [tools/irq-loaders.md](../tools/irq-loaders.md) | Load while music and effects run |

## related
- [Banking](../tasks/bank-switch-rom-ram.md): what the CPU sees at `$D000-$DFFF`.
- [Interrupts](../irq/overview.md): IRQ, NMI and their vectors.
- [Colors](../colors/README.md): the color values of the VIC-II.
- [Raster interrupt](../irq/raster-interrupt.md): a tested setup to copy.
