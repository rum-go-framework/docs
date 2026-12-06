# CLAUDE.md

Docs site for the rum-go-framework modules. Read `README.md` first: it
explains the pipeline and the README writing rules.

- Content lives in the module repos' `README.md`, never here. If a page is
  wrong, fix the README in that module's repo. Don't add pages under
  `content/docs/`: `sync.sh` deletes them, and `content/docs/*/` is gitignored.
- Hand-written files are only `content/_index.md`, `content/docs/_index.md`,
  `hugo.yaml`, `sync.sh` and the workflow.
- Check a change with `LOCAL=1 ./sync.sh && hugo --minify`. It must build
  with no ERROR lines, and `grep -o 'blob/HEAD/[^)]*' content/docs/*/_index.md`
  must show only real paths (no Go code mistaken for links).
- When editing a module README, follow the "Writing a README" section of
  `README.md`: H1 = repo name, `##` sections, code in fenced blocks,
  relative links inside the repo, full URLs to other modules, no raw HTML.
- Publish: push to `main`, or `gh workflow run docs`. Check the result with
  `gh run watch` and at https://rum-go-framework.github.io/docs/.
