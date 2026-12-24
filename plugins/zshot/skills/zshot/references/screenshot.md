# Webpage screenshot, video, PDF, and GPU textures

Capture rendered visual output of a viewport, element, or full page.

> PDF, animated images, and video require Standard; still images and GPU
> textures are free.

## Formats (chosen by extension)

- Stills: `.png`, the default, `.jpg` / `.jpeg`, `.webp`, `.tiff`, `.jxl`.
- `.pdf` — paginated document render.
- `.gif`, `.apng`, `.avif` — animated capture over a duration.
- `.astc`, `.ktx` — ASTC-compressed GPU textures; `--texture-block-size` sets
  block size from `4x4` to `12x12`, default `6x6`.

## Quick examples

```sh
zshot https://example.com -f shot.png
zshot https://example.com -f full.png --full-page
zshot https://example.com -f shot.png -x 1280 -y 800 --device-scale-factor 2
zshot https://example.com -f mobile.png --device "iPhone 12"
zshot https://example.com -f hero.png --image-selector "#hero"
zshot https://example.com -f shot.png --wait-for "css:.chart-loaded"
zshot https://example.com -f shot.jpg --image-width 1000
zshot https://example.com/post -f post.pdf --reader-mode
```

## Useful flags

- `--full-page` — capture entire scrollable height.
- `--reader-mode` — show the page's article in a clean layout, in an image, a PDF or a video. A
  page with no article is captured as it is.
- `--image-selector <CSS>` — crop to a single matched element.
- `--image-width <PX>` / `--image-height <PX>` — output dimensions.
- `--image-transparent-background` — preserve transparent backgrounds in
  `.png`, `.apng`, `.webp`, `.tiff`, `.jxl`, `.astc`, and `.ktx`.
- `-x`/`-y`, `--device`, `--device-scale-factor` — viewport and device emulation.
- `--wait-for <BOUNDARY>` — `networkidle0`, seconds like `2.5`, `css:.sel`, or `js:event`.

## Animated images (GIF / APNG / AVIF)

```sh
zshot https://example.com -f loop.gif --image-duration 5 --image-framerate 10
```

## Video (WebM / MP4)

```sh
zshot https://example.com -f clip.webm --video-duration 5

# Scroll through an article in reader mode
zshot https://example.com/post -f post.webm --reader-mode --video-duration 10 \
  --javascript 'setInterval(() => scrollBy(0, 2), 16)'
```

- Flags: `--video-duration <SECONDS>`, `--video-framerate <FPS>`,
  `--video-width`, `--video-height`, `--video-selector <CSS>`.
- `.mp4` uses VideoToolbox on macOS and downloads Cisco OpenH264 on Linux on
  first use; `.webm` works without downloading codecs. Check `zshot --formats`
  for installed encoders.

## PDF

```sh
zshot https://example.com -f page.pdf --pdf-landscape
```

- Flags: `--pdf-landscape`, `--pdf-width <IN>`, `--pdf-height <IN>`,
  `--pdf-scale`, `--pdf-prefer-css-page-size`, `--pdf-generate-tagged-pdf`,
  `--pdf-generate-document-outline`.

A URL that is itself an image, SVG included, returns that image: its own bytes for the same format,
or converted to the format and `--image-width`/`--image-height` asked for. Page flags
such as `--full-page` picture the browser's page around it instead.

Run `zshot --help image` and `zshot --help document` for all options.
