# path-to-prod

Hello-world internal app for showing a governed path to prod for vibe-coded apps.

- The agent works on its own branch and opens a draft PR into `main`.
- **Staging workspace** (`render-staging.yaml`, synced from `main`): previews on. Every PR gets its own preview (web + private Postgres), so the person making the change iterates on a live copy.
- **Prod workspace** (`render.yaml`, synced from `main`): previews off, deploys only after CI passes on the merged commit.
- PRs into `main` need code owner approval (`.github/CODEOWNERS`) and a green `ci` check (ruleset `protect-main`).
- The agent pushes and opens PRs as a GitHub App bot, so a human on the platform team can approve.
- Postgres has no public endpoint (`ipAllowList: []`). The app reaches it over the private network.

See `demo/` for preflight, reset and watch scripts, and `setup/` for one-time setup.
