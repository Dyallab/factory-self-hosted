# factory-self-hosted

Public deploy repo for the Section 9 agentic software factory. No source
here, only deployment surface: compose file, env template, installer and
docs. The runtime image is built from the
[factory](https://github.com/Dyallab/factory) repo and published to GHCR.

## Quickstart

```bash
curl -fsSL https://raw.githubusercontent.com/Dyallab/factory-self-hosted/main/install.sh | bash
```

The installer pulls `ghcr.io/dyallab/section9d:latest`, generates
`GITHUB_WEBHOOK_SECRET` and `DASHBOARD_TOKEN` when empty, creates the
`~/.config/section9/config.json` skeleton when missing, and starts the
stack with `docker compose up -d`.

Then finish the prerequisites the container reuses from the host:

```bash
opencode auth login   # once, GO subscription reused inside the container
```

Set `GH_TOKEN` (repo scope) in `.env`. Open mission control at
`http://localhost:3100` (or your `DASHBOARD_BIND` address).

## Layout

| Path | Role |
|---|---|
| `compose.yaml` | backend, dashboard, Cloudflare tunnel profile |
| `.env.example` | copy to `.env`, every secret documented |
| `install.sh` | idempotent installer, safe to re-run |
| `CHANGELOG.md` | image tag history worth knowing about |

## Image tags

`ghcr.io/dyallab/section9d:latest` tracks `main`. Pin a release with
`SECTION9_IMAGE=ghcr.io/dyallab/section9d:sha-<sha>` in `.env`.

## LAN access

Compose publishes port 3100 on loopback only by default. Set a LAN
address to reach mission control from other machines:

```bash
DASHBOARD_BIND=192.168.1.20
```

Always keep `DASHBOARD_TOKEN` set when the port leaves loopback. The
`tunnel` profile bypasses the host bind, so it always needs the token
unless `DASHBOARD_ALLOW_ANONYMOUS=1`.

## Support

* Factory source and issue tracker: [Dyallab/factory](https://github.com/Dyallab/factory)
* Deploy issues: [factory-self-hosted/issues](https://github.com/Dyallab/factory-self-hosted/issues)

## License

This repo (compose file, installer and docs) is MIT, see `LICENSE`.
The `section9d` images are built from the factory codebase, which is
MIT licensed, see the factory repo.
