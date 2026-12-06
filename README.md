# rum-go-framework docs

Live at **https://rum-go-framework.github.io/docs/**

This repo holds no documentation. Each module's `README.md` is the
documentation; this repo only collects those READMEs and turns them into a
site. To change a page, edit the README in the module's repo.

## How it works

```
module repos (README.md) ──► sync.sh ──► content/docs/<repo>/_index.md ──► hugo ──► GitHub Pages
```

1. `sync.sh` lists the org's public, non-archived repos with `gh repo list`,
   skipping `docs` and `.github`.
2. For each repo it fetches the README from the default branch through the
   GitHub API and writes `content/docs/<repo>/_index.md`. The page gets:
   - front matter: `title` = repo name, `description` = the repo's GitHub description;
   - a `GitHub · pkg.go.dev` link line;
   - the README minus its first `# H1` (the theme prints the title);
   - relative links rewritten to GitHub: `./examples` →
     `https://github.com/<org>/<repo>/blob/HEAD/examples`, relative images →
     `raw.githubusercontent.com`. Fenced and inline code are left alone,
     because Go generics such as `From[T](r.Context())` look like links.
3. Hugo builds the site with the [Hextra](https://imfing.github.io/hextra/)
   theme (a Hugo module: see `hugo.yaml`). Sidebar, search and dark mode
   come from the theme.
4. `.github/workflows/pages.yml` runs sync + build + deploy:
   - on push to `main` of this repo,
   - every night at 04:00 UTC,
   - by hand: `gh workflow run docs -R rum-go-framework/docs`,
   - on a `repository_dispatch` of type `readme-changed` (see below).

Generated pages are gitignored (`content/docs/*/`). Only `content/_index.md`
(home) and `content/docs/_index.md` (module index) are written by hand.

A repo with no README on its default branch is skipped (`skip <repo>: no
README` in the job log).

## Run it locally

Needs `gh` (logged in), `hugo` (extended) and `go` (Hugo modules use it).

```bash
./sync.sh && hugo server            # READMEs as published on GitHub
LOCAL=1 ./sync.sh && hugo server    # READMEs from ../<repo>/README.md, unpushed edits included
```

`LOCAL=1` expects the workspace layout in `rum/workspace/README.md`: this
repo checked out next to the module repos in `~/Develop/rum-go-framework/`.

## Adding a module

Nothing to do here. Create the repo in the org, make it public, give it a
`README.md` and a GitHub description. It shows up on the next run (at most
a day later, or right away with `gh workflow run docs`).

To hide a repo, archive it or make it private.

## Writing a README that reads well on the site

The README is read on GitHub, on pkg.go.dev and here, so write plain
GitHub-flavoured Markdown and nothing site-specific.

- **Start with `# <repo name>`** and then one paragraph on what the module
  is and when to use it. The H1 is dropped on the site; that first
  paragraph is what readers see first.
- **Use `##` for sections.** They become the page's table of contents.
  Don't skip levels.
- **Lead with usage.** A short, compilable example near the top beats an
  API list; godoc already lists the API.
- **Put code in fences with a language** (` ```go `, ` ```bash `) so it
  gets highlighted. Anything with `{{ }}`, `<placeholders>` or generics
  belongs in code, not prose.
- **Link inside the repo with relative paths** (`./examples`, `docs/x.md`).
  They're rewritten to GitHub. Absolute `/paths` are left as they are and
  will break on the site.
- **Link to other modules with full URLs**, e.g.
  `https://github.com/rum-go-framework/authn`.
- **No raw HTML.** Hugo is configured with `unsafe: false`, so HTML is
  stripped. Badges written as Markdown images work.
- **Keep it to one page.** Only `README.md` is published; other files in
  the repo are reachable only through links to GitHub.
- **Set the repo's GitHub description**: it becomes the page's meta
  description and search snippet.

### Layout

The content column is narrow (about 75 characters), and the "On this page"
sidebar lists `##` and `###` headings. Write for scanning:

- **Section order:** Install, Usage, concept sections, API, Errors,
  Concurrency, Anti-patterns, Testing. Skip what doesn't apply.
- **One `###` per distinct thing** (function, middleware, backend) instead
  of long bullets. Never go deeper than `###`.
- **Keep things short.** A bullet is 1–2 lines and a paragraph is one idea
  of at most 4 lines. Longer becomes a `###` or gets split.
- **Signatures go in a ` ```go ` block** under their heading, not inline in
  a sentence. Inline code is for identifiers and values.
- **Code lines stay under 80 columns.** Comments go above the line, not
  after it, and every code block gets one lead-in sentence.
- **Tables are for short cells only** (about 10 words each). Anything longer
  becomes a subsection.
- **Each anti-pattern is a `###` named after the mistake,** with 1–3
  sentences on why and optional Wrong/Right code.

## Publishing a README change right away

The nightly run picks up changes on its own. To publish sooner, run
`gh workflow run docs -R rum-go-framework/docs`. For it to happen on every
push, a module repo needs a workflow that sends the event. This needs a
token with `repo` scope on `rum-go-framework/docs`, stored as the
`DOCS_DISPATCH_TOKEN` secret:

```yaml
# .github/workflows/docs.yml in a module repo
on:
  push: { branches: [main], paths: [README.md] }
jobs:
  notify:
    runs-on: ubuntu-latest
    steps:
      - run: gh api repos/rum-go-framework/docs/dispatches -f event_type=readme-changed
        env: { GH_TOKEN: "${{ secrets.DOCS_DISPATCH_TOKEN }}" }
```

## Files

| File | What |
|---|---|
| `sync.sh` | fetches READMEs into `content/docs/` |
| `hugo.yaml` | site config, theme import, menu |
| `content/_index.md` | home page |
| `content/docs/_index.md` | module index page |
| `.github/workflows/pages.yml` | sync, build, deploy to Pages |
