---
name: test-site-locally
description: Preview this Hugo site locally and test layout or CSS changes at phone width, including finding horizontal overflow, before committing. Use when changing layouts, CSS, math or code blocks, or when asked to check how the site looks on mobile.
---

# Test the site locally (desktop and phone width)

Test the change here first; do not deploy to find out.

## Start the preview

Run in the background (Git Bash), then wait for HTTP 200:

```bash
scripts/serve.sh --port 1313 > /tmp/hugo.log 2>&1 &
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:1313/tech/sample-reference-post/
```

`content/tech/sample-reference-post/` exercises every formatting feature (math,
code, tables, images), so use it as the test page. This preview shows drafts and
uses a `localhost` base URL; never deploy from it.

## Test at phone width (built-in browser)

1. Open the page, then emulate a phone: `resize_window` width 390, height 844.
   Resize the same tab you are testing, and navigate again afterwards.
2. Measure overflow with JavaScript instead of eyeballing:

   ```js
   ({ innerWidth, scrollWidth: document.documentElement.scrollWidth })
   ```

   If `innerWidth` is larger than 390, the page is wider than the screen. That is
   the bug.
3. Find the culprit: list elements whose right edge is past the viewport.

   ```js
   [...document.querySelectorAll('body *')]
     .filter(e => e.getBoundingClientRect().right > innerWidth + 1)
     .map(e => e.tagName + '.' + e.className)
   ```

4. To try a CSS fix before editing files, inject it with a `<style>` element from
   JavaScript and re-measure. Once it works, edit the real file, reload, and
   measure again on the real build, because the injected test does not prove the
   edit landed.
5. Math: KaTeX display equations are `.katex-display`. Compare `scrollWidth` with
   `clientWidth` on each to see which one is too wide.

## Clean up

- `resize_window` with `preset: "desktop"` to clear emulation.
- Stop the server: `taskkill //F //IM hugo.exe` (Git Bash).
- `git status` should show only the intended edits.

When the change is ready, use the `publish-site` skill.
