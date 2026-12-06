#!/usr/bin/env bash
# Pulls every public repo README of the org into content/docs/<repo>/_index.md.
# LOCAL=1 reads ../<repo>/README.md instead, to preview unpushed edits.
set -euo pipefail
org=${ORG:-rum-go-framework}
out=content/docs
cd "$(dirname "$0")"
find "$out" -mindepth 1 -maxdepth 1 -type d -exec rm -rf {} +

gh repo list "$org" --no-archived --visibility public --limit 500 \
  --json name,description --jq '.[] | "\(.name)\t\(.description // "" | @json)"' |
while IFS=$'\t' read -r repo desc; do
  [[ $repo == docs || $repo == .github ]] && continue
  if [[ ${LOCAL:-} == 1 ]]; then
    readme=$(cat "../$repo/README.md" 2>/dev/null) || { echo "skip $repo: no README"; continue; }
  else
    readme=$(gh api "repos/$org/$repo/readme" -H 'Accept: application/vnd.github.raw' 2>/dev/null) || { echo "skip $repo: no README"; continue; }
  fi
  mkdir -p "$out/$repo"
  {
    printf -- '---\ntitle: %s\ndescription: %s\n---\n\n' "$repo" "$desc"
    printf '[GitHub](https://github.com/%s/%s) · [pkg.go.dev](https://pkg.go.dev/github.com/%s/%s)\n\n' "$org" "$repo" "$org" "$repo"
    # Drop the leading H1 (the theme prints the title) and point relative links at GitHub.
    # Code is left alone: Go generics like `From[T](r.Context())` look like links.
    printf '%s\n' "$readme" | sed '0,/^# /{/^# /d}' | ORG=$org REPO=$repo perl -pe '
      BEGIN { $b = "https://github.com/$ENV{ORG}/$ENV{REPO}"; $r = "https://raw.githubusercontent.com/$ENV{ORG}/$ENV{REPO}/HEAD" }
      if (/^\s*(```|~~~)/) { $f = !$f; next }
      next if $f;
      my @p = split /(`[^`]*`)/;
      for (@p) {
        next if /^`/;
        s{!\[([^\]]*)\]\((?!https?://|#|/)(?:\./)?([^)\s]+)\)}{![$1]($r/$2)}g;
        s{(?<!!)\]\((?!https?://|#|/|mailto:)(?:\./)?([^)\s]+)\)}{]($b/blob/HEAD/$1)}g;
      }
      $_ = join "", @p;
    '
  } > "$out/$repo/_index.md"
  echo "ok   $repo"
done
