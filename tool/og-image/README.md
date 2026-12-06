# Social preview image

`og.html` is the source of `web/images/og-image.png` (1200×630, referenced by
`site.seo.ogImage` in `content/portfolio.json`). To regenerate it after editing
the HTML, from the repo root (macOS, Google Chrome installed):

```bash
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new \
  --hide-scrollbars --window-size=1200,630 --force-device-scale-factor=1 \
  --virtual-time-budget=6000 --screenshot="$PWD/web/images/og-image.png" \
  "file://$PWD/tool/og-image/og.html"
```
