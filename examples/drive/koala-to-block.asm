// Explained in drive/load-picture.md: Put the parts of a Koala picture in the order they have in memory, ready for a packer.
//   java -jar KickAss.jar koala-to-block.asm -binfile -o picture.bin
//   zx0 picture.bin picture.zx0
.const kla = LoadBinary("picture.kla", BF_KOALA)

* = $5800
    .fill 1000, kla.getColorRam(i)
    .byte kla.getBackgroundColor()
    .fill 23, 0
* = $5c00
    .fill 1000, kla.getScreenRam(i)
    .fill 24, 0                 // the last 8 of these are the sprite pointers
* = $6000
    .fill 8000, kla.getBitmap(i)
