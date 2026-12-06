---
title: rum
layout: hextra-home
---

{{< hextra/hero-headline >}}
rum: Go web backends from small, independent modules
{{< /hextra/hero-headline >}}

{{< callout type="warning" >}}
**Work in progress.** rum and its modules are in early development. APIs,
templates and behaviour change without notice and there are no stable
releases. Don't use them in production or for anything that matters. For now
they're only fit for trying out on pet projects.
{{< /callout >}}

## What rum is

rum is a **scaffold CLI, not a framework**. [`rum`](https://github.com/4Sigma/rum)
generates a Go backend wired to the modules on this site, then gets out of the way:

- **The generated code is yours.** It lives in your repository. Your `main`
  and your router own the control flow, and generated code never calls into yours.
- **Modules are ordinary libraries.** Each one has its own repo, `go.mod` and
  versions. Call them from your code, with or without rum.
- **Dependencies stay light.** Cores are stdlib-first. Heavy SDKs (AWS,
  SendGrid, Redis) live only in submodules, so you download them only if you
  use that backend.
- **The stack is fixed and boring:** chi, pgx + sqlc, goose migrations,
  cobra + viper and `log/slog`.

## Quick start

```bash
go install github.com/4Sigma/rum/cmd/rum@latest
rum init        # writes a sample rum.yaml
rum scaffold    # generates the project
```

The [rum README](https://github.com/4Sigma/rum#readme) covers features,
file ownership and adding features later.

## Modules

| Area | Modules |
|---|---|
| Identity | [authn](docs/authn/), [session](docs/session/), [apikey](docs/apikey/), [password](docs/password/), [authz](docs/authz/) |
| HTTP | [httpx](docs/httpx/), [page](docs/page/) |
| Data | [db](docs/db/), [storage](docs/storage/), [pubsub](docs/pubsub/) |
| Services | [mail](docs/mail/), [pdf](docs/pdf/), [otel](docs/otel/), [blockcipher](docs/blockcipher/) |

[Browse all modules →](docs/)
