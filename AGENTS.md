# AGENTS.md

Guide for people and coding agents working on this repository: the source of
**https://www.pandel.in/**, a personal blog built with Hugo and the PaperMod
theme, hosted on GitHub Pages.

Read "Rules" first. Everything else is a how-to you can jump to.

## Contents

1. [Rules](#rules)
2. [How the site works](#how-the-site-works)
3. [Repository layout](#repository-layout)
4. [First-time setup](#first-time-setup)
5. [Write a post](#write-a-post)
6. [Markdown, math, code and images](#markdown-math-code-and-images)
7. [Preview locally](#preview-locally)
8. [Publish (build, commit, push)](#publish-build-commit-push)
9. [Edit, unpublish, hide or move a post](#edit-unpublish-hide-or-move-a-post)
10. [Add a section or page](#add-a-section-or-page)
11. [Change site settings, menu or home page](#change-site-settings-menu-or-home-page)
12. [Comments (giscus)](#comments-giscus)
13. [Upgrade Hugo, PaperMod or KaTeX](#upgrade-hugo-papermod-or-katex)
14. [GitHub and domain settings](#github-and-domain-settings)
15. [Roll back a bad deploy](#roll-back-a-bad-deploy)
16. [Move to another host or generator](#move-to-another-host-or-generator)
17. [Troubleshooting](#troubleshooting)

## Rules

- **Do not push** (any branch) and do not merge, unless the owner asks. Commit
  locally and say what is unpushed. Never force-push.
- **Ask before adding any dependency** beyond Hugo and the PaperMod theme
  (npm packages, CDN scripts, extra themes, plugins). KaTeX is already vendored
  in the repo on purpose.
- **Never change or reuse a post's `postid`**, and never remove its `aliases`
  entry. They give the post a permanent `/post/<guid>/` URL and tie comments
  to it.
- **Do not change a published post's folder name** (its slug) without a plan for
  the old URL; see [Rename a post](#edit-unpublish-hide-or-move-a-post).
- **Keep content portable:** plain Markdown, no theme shortcodes, and each
  post's images stay in the post's own folder.
- Do not commit `public/`, `resources/` or `.tools/` (all gitignored).
- Run shell scripts with **Git Bash** on Windows (see
  [Troubleshooting](#troubleshooting)).

## How the site works

- **Generator:** Hugo, pinned in `.hugo-version`. A repo-local copy is
  downloaded to `.tools/hugo/` on first use and checked against Hugo's published
  SHA-256 checksums.
- **Theme:** PaperMod, a git submodule at `themes/PaperMod`, pinned to a commit.
  It is not a release tag: the latest tag (`v8.0`) predates the layout system
  this site uses.
- **Hosting:** GitHub Pages, "Deploy from a branch" = `gh-pages` at `/ (root)`.
  There is **no GitHub Actions workflow**. The built site is committed to
  `gh-pages` by `scripts/deploy.sh`.
- **Branches:** `master` holds the source. `gh-pages` holds only built output
  and is written by the deploy script. Do not edit `gh-pages` by hand.
- **URLs:** posts live at `/tech/<slug>/` (no dates, trailing slash). Each post
  also has `/post/<guid>/`, a redirect page generated from its `aliases`.
- **Comments:** giscus, backed by GitHub Discussions in this repo (category
  `Announcements`). Mapping is by post GUID.
- **Math:** KaTeX, vendored in `static/vendor/katex/`, loaded only on pages that
  enable math (all posts under `content/tech/` by default).

## Repository layout

```text
AGENTS.md                      this file
hugo.yaml                      site config (title, menu, giscus IDs, markup)
.hugo-version                  pinned Hugo version
content/
  about/index.md               About page
  tech/_index.md               Tech section; cascades comments + math to posts
  tech/<slug>/index.md         a post (page bundle)
  tech/<slug>/<images...>      the post's images, next to index.md
layouts/_partials/
  comments.html                giscus embed (only renders with IDs + postid)
  extend_head.html             giscus backlink meta tag + KaTeX loading
static/
  CNAME                        custom domain (www.pandel.in) -> public/CNAME
  .nojekyll                    stop Pages running Jekyll over the output
  luffy.jpg                    served at /luffy.jpg
  vendor/katex/                vendored KaTeX (JS, CSS, woff2 fonts, licence)
themes/PaperMod/               theme (git submodule)
scripts/
  lib-hugo.sh                  shared: finds/downloads the pinned Hugo
  serve.sh                     local preview, drafts included
  new-post.sh                  scaffold a post with a fresh GUID
  deploy.sh                    build / commit / push to gh-pages
.tools/                        local Hugo + gh-pages checkout (gitignored)
public/                        build output (gitignored)
```

## First-time setup

Needs Git (with Git Bash on Windows) and `curl`. Nothing else: Hugo is fetched
for you.

```bash
git clone --recurse-submodules https://github.com/ajithps/ajithps.github.io
cd ajithps.github.io
scripts/serve.sh          # downloads Hugo on first run, then serves
```

If you cloned without `--recurse-submodules`:

```bash
git submodule update --init
```

## Write a post

1. Create it (generates the folder, a UUID and the redirect alias):

   ```bash
   scripts/new-post.sh my-post-slug
   ```

   The slug must be lowercase letters, digits and hyphens. It becomes the URL:
   `/tech/my-post-slug/`.

2. Edit `content/tech/my-post-slug/index.md`. The script creates this front
   matter, which starts as a draft:

   ```yaml
   ---
   title: "my post slug"
   date: 2026-11-27T21:25:35+05:30
   draft: true
   postid: "4e043b31-07ce-4134-8837-8f4c8b3668ba"
   aliases:
     - /post/4e043b31-07ce-4134-8837-8f4c8b3668ba/
   ---
   ```

   Change `title`. Optionally add `description` (shown as the summary and used
   for metadata) and `tags: ["a", "b"]`. Leave `postid` and `aliases` alone.

3. Put images in the same folder and reference them by file name.
4. Preview with `scripts/serve.sh` (drafts show up there).
5. When ready, set `draft: false`, commit, and [publish](#publish-build-commit-push).

`content/tech/sample-reference-post/` shows every formatting feature; copy from
it.

## Markdown, math, code and images

- **Headings:** `##` for sections, `###` for subsections. The post title is the
  H1, so do not use `#` in the body.
- **Math:** use `\( ... \)` for inline and `\[ ... \]` or `$$ ... $$` for
  display. **Do not use single `$ ... $`**: it is not math here, so prices like
  `$5 and $10` stay safe. Underscores inside math are safe.
- **Code:** use fenced blocks and always name the language (` ```python `,
  ` ```bash `, ` ```yaml `, ` ```diff `, ` ```text `). Copy buttons and syntax
  highlighting come from PaperMod.
- **Images:** save the file in the post folder and write `![alt text](file.png)`.
  Do not put post images in `static/`.
- **Links:** use normal Markdown links. Link to other posts with
  `/tech/<slug>/` or, to survive renames, `/post/<guid>/`.
- **Footnotes, tables, task lists, strikethrough** work as in GitHub Markdown.
- **No shortcodes** (`{{< ... >}}`) and no raw theme-specific HTML in content.

## Preview locally

```bash
scripts/serve.sh                # http://localhost:1313/, drafts shown, live reload
scripts/serve.sh --port 1400    # extra flags go to `hugo server`
```

Stop it with Ctrl+C. This shows drafts and uses a `localhost` base URL, so it is
for previewing only; never deploy from its output.

To preview the exact production build instead (no drafts, minified):

```bash
scripts/deploy.sh build         # builds, then previews it at http://localhost:1313/
```

## Publish (build, commit, push)

Publishing is three separate commands, run from **Git Bash**, on `master`, with a
clean working tree (commit your content first):

```bash
scripts/deploy.sh build --no-serve   # 1. fresh gh-pages checkout + build into public/
scripts/deploy.sh commit             # 2. copy public/ onto that checkout and commit
scripts/deploy.sh push               # 3. plain `git push origin gh-pages`
```

What each does:

- **`build [--no-serve]`** first checks out `gh-pages` afresh into
  `.tools/gh-pages-checkout` (a separate clone, not a branch in this working
  tree). It refuses if that checkout still holds a commit that was never pushed;
  run `push` first, or delete the folder to discard it. It then builds the
  production site into `public/`, checks it has `index.html`, `CNAME`,
  `.nojekyll` and `sitemap.xml`, and records which commit it was built from.
  Without `--no-serve` it then previews the build; the preview renders to memory
  so `public/` keeps the real `https://www.pandel.in/` URLs. Drafts and
  future-dated posts are excluded.
- **`commit`** replaces the contents of the `gh-pages` checkout with `public/`
  and commits there. Nothing is pushed. It refuses if `public/` was built from a
  different commit than `HEAD`. Inspect the result with
  `git -C .tools/gh-pages-checkout log --stat -1`.
- **`push`** runs a plain `git push origin gh-pages` from that clone, after
  listing the commits and asking for confirmation (`-y` skips the question).
  It never forces. A rejected push means `gh-pages` changed elsewhere.

Pages usually updates within a minute or two. Then check
https://www.pandel.in/ and the new post's URL.

Environment variables: `DEPLOY_REMOTE=<url>` (push target, default `origin`),
`DEPLOY_BRANCH=<name>` (default `gh-pages`), `DEPLOY_ANY_BRANCH=1` (allow
building from a branch other than `master`). Do not set these for a real deploy.

Pushing `master` (the source) is separate from deploying and is the owner's
call.

## Edit, unpublish, hide or move a post

- **Edit a published post:** change the Markdown, commit, then
  build/commit/push. Keep `postid`, `aliases` and the folder name.
- **Hide a published post:** set `draft: true`, redeploy. The page and its
  `/post/<guid>/` redirect disappear from the site (404). The Markdown stays in
  the public repo.
- **Delete a post:** remove its folder, redeploy. Existing links will 404.
- **Rename a post (change its slug):** avoid it. If you must, rename the folder
  and add the old path to `aliases` next to the `/post/<guid>/` entry:

  ```yaml
  aliases:
    - /post/4e043b31-07ce-4134-8837-8f4c8b3668ba/
    - /tech/old-slug/
  ```

  Keep `postid` unchanged so comments stay attached.
- **Schedule a post:** set a future `date` and leave `draft: false`. It is
  excluded from builds until that time. Rebuild and redeploy after the date
  passes; nothing publishes automatically.
- **Future posts missing right after creation:** `new-post.sh` stamps the
  current time. If a build runs within a second or two and is skipped, rebuild.

## Add a section or page

New section (for example `Notes`, served at `/notes/`):

1. Create `content/notes/_index.md`. Copy `content/tech/_index.md` to get the
   same comments and math settings:

   ```yaml
   ---
   title: Notes
   cascade:
     params:
       comments: true
       math: true
   ---
   ```

2. Add posts under `content/notes/<slug>/index.md` with `postid` and `aliases`
   as for tech posts. `scripts/new-post.sh` only creates posts under
   `content/tech/`; for another section, copy a post folder and generate a new
   GUID (never reuse one).
3. Add it to the menu in `hugo.yaml`:

   ```yaml
   menus:
     main:
       - name: Notes
         pageRef: /notes
         weight: 15
   ```

4. To list the section's posts on the home page too, add it to
   `params.mainSections` in `hugo.yaml`: `mainSections: [tech, notes]`.

New standalone page (no comments): `content/<name>/index.md` with a `title`,
then a menu entry as above. The About page (`content/about/index.md`) is the
model.

## Change site settings, menu or home page

All in `hugo.yaml`:

- **Site title:** `title`.
- **Home page heading and text:** `params.homeInfoParams` (Markdown is allowed in
  `Content`). The contact address `ajith@pandel.in` lives there; keep it.
- **Menu:** the `menus.main` list; `weight` sets the order.
- **Posts per page:** `pagination.pagerSize`.
- **PaperMod options** (reading time, table of contents, copy buttons, cover
  images, social icons, and so on): set under `params`. See the PaperMod
  documentation and `themes/PaperMod/hugo.yaml`.
- **Base URL:** `baseURL: https://www.pandel.in/`. Do not change it for local
  work; the preview server overrides it by itself.
- **Static files** (served as-is at the site root): put them in `static/`.
  `static/CNAME`, `static/.nojekyll` and `static/luffy.jpg` must stay.
- **Theme overrides:** put a file in `layouts/` with the same path as the theme's
  (for example `layouts/_partials/footer.html`) to override it. Never edit files
  inside `themes/PaperMod/`.

## Comments (giscus)

How it is wired:

- `layouts/_partials/comments.html` emits the giscus script only when the page
  has a `postid` **and** `params.giscus.repoId` and `categoryId` are non-empty.
  So About, home and list pages never show comments.
- Settings: `data-mapping="specific"`, `data-term=<postid>`, `data-strict="1"`.
  Each post's discussion is titled with its GUID, so comments follow the post
  across slug, URL or host changes.
- `layouts/_partials/extend_head.html` adds
  `<meta name="giscus:backlink" content="https://www.pandel.in/post/<guid>/">`
  so the discussion links back to the permanent URL.
- The `comments: true` flag comes from `content/tech/_index.md`'s `cascade`.
  Set `comments: false` in a post's front matter to turn comments off for it.

Change the discussions repo or category:

1. In the target repo: enable Discussions, create or pick a category (type
   `Announcements` is recommended), and install https://github.com/apps/giscus.
2. At https://giscus.app enter the repo, choose the category, choose
   "Discussion title contains a specific term", tick "Use strict title
   matching", and copy `data-repo-id` and `data-category-id` from the generated
   snippet (the term value you type there is ignored).
3. Update `params.giscus` in `hugo.yaml`: `repo`, `repoId`, `category`,
   `categoryId`. The IDs are public and not secret.
4. Rebuild and redeploy. Existing discussions stay in the old repo; copy or
   re-create them there if you want history to move.

Moderation: manage discussions and comments in GitHub Discussions of the repo.

## Upgrade Hugo, PaperMod or KaTeX

**Hugo**

1. Pick a release at https://github.com/gohugoio/hugo/releases and confirm
   PaperMod's `min_version` in `themes/PaperMod/theme.toml` is satisfied.
2. Put the version number (for example `0.171.0`) in `.hugo-version`.
3. Run `scripts/serve.sh`; it downloads and checksum-verifies the new binary.
4. Run a production build and fix any warnings or deprecations:
   `scripts/deploy.sh build --no-serve`.
5. Commit `.hugo-version` (and any fixes).

**PaperMod** (submodule, pinned to a commit)

```bash
git -C themes/PaperMod fetch origin
git -C themes/PaperMod checkout <commit-or-branch>
scripts/serve.sh            # check the site, layouts/ overrides and math/comments
git add themes/PaperMod
git commit -m "Update PaperMod to <short-sha>"
```

Check `layouts/_partials/` overrides still match the theme's partials after an
update. Do not move to a tag unless the tag still supports this site's layout
paths (`layouts/_partials/`, which needs a recent theme).

**KaTeX** (vendored, no CDN)

1. Choose a version on https://www.npmjs.com/package/katex and download the
   package tarball for it. Verify its published checksum.
2. Replace the files in `static/vendor/katex/`: `katex.min.js`,
   `katex.min.css`, `contrib/auto-render.min.js`, the `fonts/*.woff2` files and
   `LICENSE`.
3. Preview a post with math (the sample post has plenty) and check the browser
   console for errors.
4. Commit the vendor change on its own, separate from other work.

## GitHub and domain settings

One-time settings on GitHub:

- **Pages:** Settings > Pages > Source: "Deploy from a branch", Branch
  `gh-pages`, folder `/ (root)`. Custom domain `www.pandel.in`. "Enforce HTTPS"
  on.
- **Discussions:** enabled, with an `Announcements` category.
- **giscus app:** installed on the discussions repo.
- **Custom domain file:** `static/CNAME` (content `www.pandel.in`) is copied to
  the root of the built site, which Pages uses for the domain when deploying
  from a branch. Keep it.

## Roll back a bad deploy

`gh-pages` history is linear and every deploy is one commit. To undo one,
**revert** it (a normal commit, no force push):

```bash
git -C .tools/gh-pages-checkout fetch origin
git -C .tools/gh-pages-checkout reset --hard origin/gh-pages
git -C .tools/gh-pages-checkout revert --no-edit HEAD
git -C .tools/gh-pages-checkout push origin gh-pages
```

Or fix the source and run build, commit and push again; the fix goes on top as a
new commit. The old broken commit stays in history, which is fine.

## Move to another host or generator

The content is built to travel:

- **Posts** are plain Markdown with YAML front matter; images sit beside each
  post. Another static generator can read `content/` directly.
- **URLs:** keep `/tech/<slug>/` and recreate `/post/<guid>/` redirects from
  each post's `postid`. Every post lists its redirect in `aliases`.
- **Comments:** discussions are keyed by `postid`, not URL, so the same giscus
  setup works on any host as long as the GUID is passed as the term.
- **Another host (Netlify, Cloudflare Pages, etc.):** run
  `hugo --gc --minify` (with the version in `.hugo-version`) and publish
  `public/`. Keep `static/CNAME` only for GitHub Pages.

## Troubleshooting

- **Live links point to `localhost`:** `public/` was overwritten by a preview
  server. The deploy script now renders its preview to memory. Re-run
  `scripts/deploy.sh build --no-serve`, then `commit` and `push`. Never copy
  output from `hugo server`.
- **`bash` runs the wrong shell on Windows:** plain `bash` may be WSL's. Use
  Git Bash explicitly:
  `& 'C:\Program Files\Git\bin\bash.exe' scripts/deploy.sh build --no-serve`.
  Push needs your GitHub credentials, which Git Bash already has through Git
  Credential Manager.
- **New post missing from the preview:** drafts only show with `scripts/serve.sh`
  (it passes `-D`). A post dated in the future needs `hugo server -F` or a date
  in the past.
- **Post is 404 after deploy:** wait a few minutes, then check the Actions tab
  for the "pages build and deployment" run, and Settings > Pages (source
  `gh-pages`, `/ (root)`). Confirm `draft: false`.
- **Math shows raw `\(` or `\[`:** the page needs `math: true` (set for
  everything under `content/tech/` by the section's cascade). Inside code spans
  and blocks, math is intentionally not rendered. Single `$...$` is not
  supported; use `\( \)`.
- **No comments box:** the post needs a `postid`, and `repoId` and `categoryId`
  must be set in `hugo.yaml`. Comments are also off on About, home and lists by
  design.
- **`deploy.sh build` says the checkout has an unpushed commit:** run
  `scripts/deploy.sh push` first, or delete `.tools/gh-pages-checkout` to discard
  that commit.
- **`deploy.sh commit` says there is no checkout:** run `scripts/deploy.sh build`
  first; it creates the checkout.
- **`deploy.sh build` says the working tree is dirty:** commit or stash first;
  the build must correspond to a commit.
- **`new-post.sh` cannot make a UUID:** it tries `uuidgen`, `/proc`, PowerShell
  and Python in that order. Run it from Git Bash on Windows; the Microsoft Store
  `python3` stub is skipped on purpose.
- **Hugo download fails:** check network access to github.com. The script
  verifies the SHA-256 against Hugo's published checksums and refuses a
  mismatch.
- **Theme folder empty or missing files:** run `git submodule update --init`.
- **Changed `hugo.yaml` and nothing happened in preview:** restart
  `scripts/serve.sh`.

## Commit conventions

- Short imperative subject line; add a body when the reason is not obvious.
- Keep separate concerns in separate commits (for example vendored KaTeX
  updates on their own).
- Commit content and code before running `deploy.sh build`.
