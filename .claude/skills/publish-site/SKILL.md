---
name: publish-site
description: Build, commit, push and verify a deploy of this Hugo site (www.pandel.in) to GitHub Pages. Use when asked to publish, deploy, ship or push site changes, or to check whether a deploy has gone live.
---

# Publish the site and verify it is live

`AGENTS.md` ("Publish (build, commit, push)") is the source of truth for what each
`scripts/deploy.sh` command does and its refusals. This skill is the run order plus
the verification step. Run everything from Git Bash in the repo root.

## Steps

1. **Commit source first.** `deploy.sh build` needs a clean tree on `master`. Commit
   the content/layout change with a descriptive message. Do not push yet.
2. **Build:** `scripts/deploy.sh build --no-serve`. Expect "Built N files from <sha>".
3. **Commit the build:** `scripts/deploy.sh commit`, then check
   `git -C .tools/gh-pages-checkout log --stat -1`. The diff should touch only the
   files you expect. If it touches many unrelated files, stop and investigate.
4. **Push the source first, if asked:** `git push origin master`, only when the user
   asked to update master on the remote. AGENTS.md says pushing `master` is the
   owner's call, so ask if they did not say. When they did ask, push `master`
   before `gh-pages`, so the source on the remote is never behind what is deployed.
5. **Push the build:** `scripts/deploy.sh push -y` (plain push, never forced).
6. **Verify** (below). Do not report "live" until it passes.

## Verify the deployment

The deploy is done when GitHub Actions finishes for the `gh-pages` commit, not when
the push returns. Use the sha printed by `push` (the `gh-pages` commit):

```bash
curl -s https://api.github.com/repos/ajithps/ajithps.github.io/commits/<gh-pages-sha>/check-runs | grep -E '"name"|"status"|"conclusion"'
```

Wait for the run named `deploy` to show `"status": "completed"` and
`"conclusion": "success"`. The combined `/status` endpoint may stay `pending`
because there are no legacy statuses; ignore it and use `check-runs`. `gh` is not
installed on this machine, so use curl against the public API. Poll every ~10 s
with a loop; do not use a long `sleep`.

Then check the live page:

```bash
curl -s "https://www.pandel.in/<path>/?x=$RANDOM" | grep -c "<string you changed>"
```

- **Production HTML is minified.** Grep for the minified form, for example
  `katex-display{overflow-x:auto`, not the source form with spaces. A zero here
  while the check run is `success` usually means a wrong search string, so look at
  the page (`grep -o "keyword[^<]*"`) before concluding it failed.
- Pages sends `Cache-Control: max-age=600`, so a browser can show a stale copy for
  up to 10 minutes. Use a cache-busting query when checking by curl.

## Rollback

See AGENTS.md "Roll back a bad deploy".
