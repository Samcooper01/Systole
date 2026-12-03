# The project-page banner

`banner.html` is the source for `docs/banner.png`, the 1600 by 400 strip (rendered at 2400 by 600) at the top of the
repository README, and for `docs/preview.png`, the 1200 by 627 image shown when the page link
is shared. `render.py` fills in the fonts and the chip picture and screenshots the page with a
headless Chromium:

    python3 render.py /path/to/chrome

Fonts are [IBM Plex Sans and IBM Plex Mono](https://github.com/IBM/plex) (latin subsets from
[Fontsource](https://fontsource.org)), under the SIL Open Font License.
