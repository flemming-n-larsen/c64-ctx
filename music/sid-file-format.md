---
type: reference
domain: music
granularity: atomic
verified: source
summary: "The PSID and RSID file format, versions 1 to 5: header, flags, speed and memory map."
keywords: [SID file, PSID, RSID, HVSC, SID header]
---

# The .sid file format
What is in a `.sid` music file: where the tune goes in memory, which addresses to call, how often to call them, and which SID model it was made for. Use it to write a program that reads such files.

## facts
- A `.sid` file is a header followed by C64 data. The data is the tune together with its own player.
- Numbers in the header have the high byte first. The load address at the start of the data is the other way round, with the low byte first, as in a `.prg`.
- To play a **PSID** tune, call init once and then call play again and again.
- **RSID** tunes need a real C64. They set up their own interrupts, so there is no play address.
- The header is `$76` bytes long in version 1, and `$7C` bytes in versions 2 to 5.
- Version 3 adds a second SID, and version 4 a third. Version 5 allows up to 15 SIDs, and adds longer texts, and song lengths after the data.

## lookup
### header

| offset | type | field | content |
|---:|---|---|---|
| `+00` | STRING | magicID | `PSID` or `RSID` |
| `+04` | WORD | version | 1 to 5; RSID 2 to 5 |
| `+06` | WORD | dataOffset | where the data starts: `$0076` or `$007C` |
| `+08` | WORD | loadAddress | 0: the first two bytes of the data are the address |
| `+0A` | WORD | initAddress | called with the song number − 1 in A; 0: the load address |
| `+0C` | WORD | playAddress | 0: init sets up an interrupt |
| `+0E` | WORD | songs | 1 to 256 |
| `+10` | WORD | startSong | 1 to `songs` |
| `+12` | LONGWORD | speed | one bit per song: 0 once per frame, 1 CIA 1 timer A |
| `+16` | STRING | name | 32 bytes |
| `+36` | STRING | author | 32 bytes |
| `+56` | STRING | released | 32 bytes |
| `+76` | WORD | flags | from version 2, see below |
| `+78` | BYTE | startPage | first free page; 0: nothing else is used; `$FF`: no page is free |
| `+79` | BYTE | pageLength | number of free pages |
| `+7A` | BYTE | secondSIDAddress | versions 3 and 4: `$42` is `$D420` |
| `+7B` | BYTE | thirdSIDAddress | version 4 |
| `+7A` | BYTE | multiSidConfig | version 5: number of SIDs and distance |
| `+7B` | BYTE | sidAddressConfigStart | version 5: address of the second SID |

### flags

| bits | field | values |
|---|---|---|
| 0 | SID/MUS player | 1: data for Compute!'s Sidplayer, without a player |
| 1 | PlaySID-specific / C64 BASIC | RSID: 1 is a BASIC program |
| 2-3 | Video standard | 0 unknown, 1 PAL, 2 NTSC, 3 both |
| 4-5 | SID model | 0 unknown, 1 6581, 2 8580, 3 both |
| 6-9 | Multi-SID fields | versions 3 and 4: models of the second and third SID; version 5: left and right |
| 10 | Embedded song lengths | version 5 |
| 11 | FM OPL | version 5 |
| 12-15 | Reserved | 0 |

### memory map for a PSID call

| address of init or play | `$01` |
|---|---|
| below `$A000` | `$37` |
| below `$D000` | `$36` |
| `$E000` and above | `$35` |
| else, `$D000`–`$DFFF` | `$34` |

### CIA 1 timer A, when `speed` says so

| system | value |
|---|---|
| PAL | `$4025` |
| NTSC | `$4295` |

## examples
Kick Assembler reads the file with `LoadSid`: see [irq-music-player.md](irq-music-player.md).

## constraints
- A reader MUST use `dataOffset` and MUST NOT expect a fixed header size.
- When `loadAddress` is 0, the two address bytes MUST NOT be loaded into memory.
- A text of 32 bytes has no 0 at the end. In version 5 the three texts MAY have other lengths in the same 96 bytes.
- RSID MUST have `loadAddress`, `playAddress` and `speed` 0. Its tune MUST NOT start below `$07E8`.
- In version 5, song lengths at the end of the file MUST NOT be loaded into memory.
- The bytes at `+7A` and `+7B` and the flag bits 6 to 9 mean other things in version 5 than in 3 and 4. Look at the version first.

## verification
- Covers: offsets, types and names of the header, the flag bits, the memory map and the timer values, against the specification of 2026-10-09.
- `scripts/test-sources.ps1` compares the tables with the file from HVSC. The file is locked by its SHA-256. When HVSC changes the file, the test says so, and this page has to be read again.

## links
- play a tune: [irq-music-player.md](irq-music-player.md)
- tune behind the ROM: [tune-integration.md](tune-integration.md)
- PAL and NTSC: [pal-ntsc-playback.md](pal-ntsc-playback.md)
- SID models: [../sid/model-detect.md](../sid/model-detect.md)

## sources
- specification: [HVSC `SID_file_format.txt`](https://www.hvsc.c64.org/download/C64Music/DOCUMENTS/SID_file_format.txt), last updated 2026-10-09, SHA-256 `153e14fef37b4e54189425b3c35b035140532a97a554a536238fd4cf0a1a46e7`.
