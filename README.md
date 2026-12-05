![section9d](assets/readme.jpg)

# Section 9 - Self-Hosted

Agentic software factory: GitHub issues and cron triggers become merged pull requests. Product page: <https://factory.dyallab.com.ar/>.

## Quickstart

```bash
curl -fsSL https://raw.githubusercontent.com/Dyallab/factory-self-hosted/main/install.sh | bash
opencode auth login   # once
```

Set `GH_TOKEN` (repo scope) in `.env`, then `docker compose up -d`. Open mission control at `http://localhost:3100`.

`ghcr.io/dyallab/section9d:latest` tracks `main`. Pin a release with `SECTION9_IMAGE=ghcr.io/dyallab/section9d:sha-<sha>` in `.env`.

LAN access: set `DASHBOARD_BIND` to a LAN address in `.env`. Keep `DASHBOARD_TOKEN` set whenever the port leaves loopback.

## Support

Deploy issues: [factory-self-hosted/issues](https://github.com/Dyallab/factory-self-hosted/issues)
