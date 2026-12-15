# path-to-prod

Hello-world internal app for showing a governed path to prod for vibe-coded apps.

- `staging` branch: the agent pushes here. Synced by `render-staging.yaml` in the staging workspace, deploys on every commit.
- `main` branch: prod. Synced by `render.yaml` in the prod workspace, deploys only after CI passes.
- PRs from `staging` into `main` need code owner approval (`.github/CODEOWNERS`) and a green `ci` check.
- The agent pushes and opens PRs as a GitHub App bot, so a human on the platform team can approve.

See `demo/` for preflight, reset and watch scripts, and `setup/` for one-time setup.
