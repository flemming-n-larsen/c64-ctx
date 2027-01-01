// Explained in drive/load-picture.md: A disk image with the packed picture, its sectors 13 apart.
.disk [filename="picture.d64", name="PICTURES", id="01", interleave=13] {
    [name="PICTURE", type="prg", segments="Picture"]
}
.segment Picture [start=$8000]  // the address where the loader puts it
    .import binary "picture.zx0"
