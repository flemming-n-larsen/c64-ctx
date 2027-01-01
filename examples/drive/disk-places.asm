// Explained in drive/direct-load.md: Where Kick Assembler puts the files of a .disk, for #import.
#importonce

// How many sectors a file needs. Two bytes more than the data: the address at the beginning
.function Blocks(begin, end) .return ceil((end - begin + 2)/254)

// From the sizes of all files in the order of the .disk, to a list of their places: track*256 + sector.
// It counts as Kick Assembler 5.25 does: from track 1, past track 18, each sector "interleave" after the last one
.function Places(sizes, interleave) {
    .var places = List()
    .var used = Hashtable()
    .var track = 1
    .var sector = 0
    .var sectors = 21           // on this track
    .var left = 21              // and how many of them are free
    .for (var file = 0; file < sizes.size(); file++) {
        .for (var block = 0; block < sizes.get(file); block++) {
            .if (left == 0) {
                .eval track = track == 17 ? 19 : track + 1
                .eval sectors = track < 18 ? 21 : track < 25 ? 19 : track < 31 ? 18 : 17
                .eval left = sectors
                .eval sector = 0
            }
            .while (used.containsKey(track*256 + sector)) .eval sector = mod(sector + 1, sectors)
            .if (block == 0) .eval places.add(track*256 + sector)
            .eval used.put(track*256 + sector, 1)
            .eval left--
            .eval sector = mod(sector + interleave, sectors)
        }
    }
    .return places
}
