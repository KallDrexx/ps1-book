# Book diagrams

Every diagram in the book is a hand-written SVG stored next to the Markdown that uses it, in an `img/` folder:

    parts/part-03-.../ch14-rendering-polygons/img/quad-split.svg
    appendices/img/tpage-clut-words.svg

and included with `![alt text](img/quad-split.svg)`. `tools/build_book.py` embeds the SVGs in the PDF and bundles
them in the EPUB. Check one with `tools/diagrams/render.sh file.svg [out.png]` (needs Chromium) and look at the PNG (write it under `build/`, which is git-ignored; the PNG has blank space below the drawing).

## Style

* Self-contained SVG 1.1: `viewBox` with no `width`/`height`, no scripts, no `id`/`class`/`<style>`, no external
  fonts or images, so it can be embedded anywhere. Include a `<title>` (and `<desc>` if the picture is complex).
* First element after `<title>`: a white `<rect width="100%" height="100%" fill="#fff"/>` background.
* Keep the viewBox at most ~760 units wide so the text scales to about the size of body text on a page.
* Text: `font-family="DejaVu Sans Mono, Liberation Mono, monospace"` for code, registers, hex and addresses;
  `font-family="Helvetica, Liberation Sans, Arial, sans-serif"` for prose labels. Size 12-14, `fill="#1a1a1a"`.
  Explicit coordinates and `text-anchor` for every text element; no text may overlap a line or another label.
* Boxes: `fill="#f4f6fa" stroke="#333" stroke-width="1.5"`. Emphasis fill `#fff3cd`, accent/arrow colour `#0b4f9c`,
  secondary/"free"/unused areas `#eeeeee` with a dashed stroke (`stroke-dasharray="5 4"`). Arrowheads via an inline
  `<marker>` defined in `<defs>` (the marker needs an `id`; arrows are the only permitted ids, named `a` plus the file's initials if you like).
* Keep every number, label and annotation of the original ASCII figure. Do not "improve" the content.
