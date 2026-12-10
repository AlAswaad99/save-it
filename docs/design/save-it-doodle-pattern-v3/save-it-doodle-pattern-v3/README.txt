Save It - dense doodle background pattern (WhatsApp style), v3

Three layers per tile, packed tightly at random angles:
  1. The four Save It illustrations (cycle, pointing hand, shop and card, location pin),
     the largest doodles, about 60 to 73 pt. The hand and the shop are lightened because
     their fills read heavier than line work.
  2. 47 small food, saving and sustainability line doodles, about 22 to 31 pt.
  3. Tiny filler shapes in every gap, about 6 to 13 pt: dots, rings, sparkles, plus
     signs, squiggles, hearts, stars, triangles and crescents.
  Per 2048 px tile: 34 illustrations, about 685 doodles, about 2,000 fillers.

Files
  pattern-tile-green.png        seamless 2048 x 2048 tile, transparent, full-strength ink (#4F6B32)
  pattern-tile-terracotta.png   the same tile in terracotta (#B5543A), identical layout
  preview-*.png                 phone screens (780 x 1688, @2x) on the app's light (#F7F3EC)
                                and dark (#2B2926) backgrounds
  pattern-comparison.png        all four previews side by side
  doodles-green/, doodles-terracotta/
                                the 47 doodles and 9 filler shapes as separate SVGs (24 x 24)

The tile is 1024 logical px wide (2048 px at @2x), so nothing repeats within one phone
screen. The previews use 20% opacity on light and 28% on dark.

Flutter
  DecoratedBox(
    decoration: BoxDecoration(
      color: SaveItColors.background,          // or SaveItColors.dark
      image: DecorationImage(
        image: AssetImage('assets/images/pattern-tile-terracotta.png'),
        repeat: ImageRepeat.repeat,
        scale: 2.0,                            // 2048 px tile -> 1024 logical px
        opacity: 0.20,                         // 0.28 on the dark background
        alignment: Alignment.topLeft,
      ),
    ),
    child: ...,
  )

Licence: line doodles from Lucide (ISC licence, free for commercial use); filler shapes
drawn for Save It; the four illustrations are the client's supplied artwork.
