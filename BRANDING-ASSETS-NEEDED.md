# Branding assets still needed for SnipeMotion

Generated during the SnipeMotion → SnipeMotion rebrand. The functional icon set is in place
(`SNIPEMOTION-icon.png` / `SNIPEMOTION-WORD.png` masters); these items carry upstream-derived art or
missing derivation steps:

- `assets/app-icon/snipemotion.svg`, `snipemotion-small.svg`, `hicolor/scalable/...snipemotion.svg`,
  `docs/brand/snipe-*.svg` — DONE: vector-traced from the raster masters with vtracer.
- `assets/app-icon/snipemotion-nightly*` — same art as stable; upstream's deep-background Nightly
  derivation is not reproducible from the raster masters. Re-render when the variant exists and
  refresh `nightly-provenance.json`.
- `docs/images/`, `docs/guide/images/` — screenshots still show SnipeMotion UI; retake from a
  SnipeMotion build.
- `docs/brand/` — the 8 upstream `artcraft-*` files were removed; `snipe-*` files are vector traces over the
  raster masters.
- `assets/icons/snipemotion-*.svg` — UI tool icons renamed from `snipemotion-*`; the artwork is
  original upstream work (Lucide-grid style) and stays, but may want a restyle pass for Snipe.
