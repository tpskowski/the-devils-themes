# Theme releases

Each theme has its own `major.minor.patch` version. Keep its ID stable.
For any changed ZIP, increase the version in `theme.json` and `index.json`,
rebuild, then update `sha256` and `releaseNotes`. Commit source, preview,
ZIP and catalogue together. Documentation alone needs no version bump.

From the Toys checkout, run `node --import tsx ../the-devils-themes/tools/check-releases.mjs origin/main`.
The check compares against the themes repository's `origin/main`. After merge,
GitHub Actions tags each changed theme (e.g. `shinra-v1.0.0`) and attaches
the checked ZIP to its release. Toys reads the catalogue from `main`.

## Shinra development

Edit [the theme source](themes/shinra) and keep generated files outside it.
Run these commands from the adjacent Toys checkout with its dependencies installed.

```sh
npm run themes:validate -- ../the-devils-themes/themes/shinra
npm run themes:preview -- ../the-devils-themes/themes/shinra
npm run themes:bundle -- ../the-devils-themes/themes/shinra ../the-devils-themes/dist/shinra.devilstheme.zip
npm run themes:validate -- ../the-devils-themes/dist/shinra.devilstheme.zip
```

After preview generation, run `tools/shinra-sample.ps1` and `tools/shinra-checks.ps1`
from this repository. Inspect the generated `themes/*.preview.html` pages in
Codex. Capture the 800px-wide sample as `preview.jpg` before bundling.
Rebuild the original pixel art with `python tools/shinra-art.py` and Pillow.

## Classic Blue and API 1

[Materia UI](https://github.com/bruceblay/materia-ui/tree/f23751af0d39fe26ab7ab4c4c36cf36efac1009d/packages/css/src)
supplies the reference colors, gradients and bevels. Pixelify Sans replaces
the noncommercial Reactor7 font. Shinra is room-only and leaves dice independent.

- Type size and line-height limits prevent exact menu metrics.
- An animated selection hand needs an indicator slot and motion preset.
- Separate input and scrollbar hooks would allow custom slider and scroll thumbs.
- Separate gauge parts would allow independently animated fills and labels.
- Keep map swatches, label sizes, room palettes and drag cursors under Toys'
  control. Check that grit shows one loss gauge with a critical warning.
