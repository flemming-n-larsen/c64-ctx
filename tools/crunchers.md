---
type: reference
domain: tools
granularity: crunchers
verified: links
summary: "Compressors for C64 programs and demo data, on PC and on the C64 itself."
keywords: [crunchers, packer, decruncher, Exomizer, TSCrunch, Dali, ByteBoozer, Pucrunch]
---

# Crunchers
A cruncher packs a program or its data so that it takes less space. Here are crunchers for PC and for the C64 itself, and what to think of when you choose one.

## facts
- You can pack a whole program so that it unpacks itself. You can also pack data that your code or loader unpacks while the demo runs.
- Loader systems often come with their own cruncher. Choose the loader first; see [irq-loaders.md](irq-loaders.md).
- You have to choose between small size and fast unpacking. A packer that codes whole bytes unpacks fast; one that codes single bits packs smaller. Measured on the same three files: [../algorithms/packers.md](../algorithms/packers.md).
- How the methods work, with tested unpackers, is in [../algorithms/compression.md](../algorithms/compression.md).

## lookup — PC
| tool | by | newest seen | notes |
|---|---|---|---|
| [Exomizer](https://bitbucket.org/magli143/exomizer) V3.1.2 | Zagon | 2023-11-25 | CSDb [238365](https://csdb.dk/release/?id=238365). |
| [TSCrunch 1.4](https://github.com/tonysavon/TSCrunch) | Antonio Savona | 2026-12-28 | Codes whole bytes, LZ and RLE, made for fast unpacking; also makes self-extracting programs. Apache-2.0. A Kick Assembler plugin exists: CSDb [266999](https://csdb.dk/release/?id=266999). |
| [Dali](https://github.com/bboxy/bitfire/tree/master/packer/dali) V0.3.5 | Bitbreaker | 2024-11-05 | Source is part of Bitfire. CSDb [247483](https://csdb.dk/release/?id=247483). |
| ByteBoozer 2.0 | HCL | 2016 | CSDb [145031](https://csdb.dk/release/?id=145031). [Extended version](https://github.com/luigidifraia/ByteBoozer2) by another author. |
| [Pucrunch](https://a1bert.kapsi.fi/Dev/pucrunch/) | Pasi Ojala | — | LZ77 and RLE with Elias gamma codes; needs no extra memory to unpack. Last updated 2008. |
| Subsizer 0.6 | tlr | 2017-04-21 | CSDb [155657](https://csdb.dk/release/?id=155657). |
| Doynamite 1.1 | Bitbreaker | 2014-03-10 | CSDb [129574](https://csdb.dk/release/?id=129574); version 1.0 by Doynax. |

## lookup — on the C64
| tool | by | CSDb |
|---|---|---|
| ByteBoozer 1.0 | HCL | [15274](https://csdb.dk/release/?id=15274) |
| 2MHz Time Cruncher V5.0 | Stoat and Tim | [30939](https://csdb.dk/release/?id=30939) |
| The Cruncher AB V1.0 | Zizyphus and Skyflash / Oneway; fixed by Crossbow | [48475](https://csdb.dk/release/?id=48475) |
| Byte Boiler V1.0 | Zizyphus and Skyflash / Oneway | [51249](https://csdb.dk/release/?id=51249) |
| Level-Crusher V1.0 | Taboo | [69129](https://csdb.dk/release/?id=69129) |

## constraints
- The decruncher, the code that unpacks, needs memory too. Plan its address, its zero-page use and any buffer.
- When you unpack in place, the packed data often has to overlap the unpacked data in a certain way. Read the tool's manual first.

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01; CSDb numbers on 2026-12-30. The programs have not been run.

## links

- loaders: [irq-loaders.md](irq-loaders.md)
- memory map: [../memory/README.md](../memory/README.md)
- transfer to hardware: [transfer.md](transfer.md)

## sources

- project page: https://bitbucket.org/magli143/exomizer
- project page: https://github.com/tonysavon/TSCrunch
- project page: https://github.com/bboxy/bitfire
- project page: https://github.com/luigidifraia/ByteBoozer2
- project page: [Pucrunch](https://a1bert.kapsi.fi/Dev/pucrunch/)
- release data: https://csdb.dk/
