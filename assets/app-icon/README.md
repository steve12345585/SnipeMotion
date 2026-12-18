# SnipeMotion app icon

**Master:** `docs/brand/snipemotion-icon.png` (Snipe brand art). `snipemotion.svg` /
`snipemotion-small.svg` are vector-traced from the raster master;
trace exists; `trace.py` documents how upstream traced the master from source art and can be
re-run on a Snipe vector source.

**Palette:** the SnipeMotion tile field carries the app's brand colour; the padded files add
Apple's transparent margin (tile = 824/1024 of the canvas); Windows and Linux use the tile edge
to edge.

Files:

- `snipemotion.svg`, `snipemotion-small.svg` — master marks (vector traces)
- `snipemotion-1024.png` — 1024px master
- `snipemotion-padded-1024.png` — 1024px with macOS padding
- `snipemotion-macos-512.png` — macOS source raster
- `snipemotion.ico` — Windows icon (16–256px)
- `snipemotion-nightly*` — nightly set (same art as stable for now; see `nightly-provenance.json`)
- `hicolor/` — Linux desktop icon set incl. the scalable SVG
- `trace.py` — provenance: how the vector master was traced upstream
