# Development

Use Python 3.13 and Node 24 to match the application CI job. The Docker builds use Python 3.15 for the backend and Node 26 LTS for the frontend. From the repository root create and activate a virtual environment in `backend/.venv`, then initialize a private SQLite development configuration. Choose a fresh checkout separate from your Compose instance.

```sh
python -m venv backend/.venv
# POSIX: source backend/.venv/bin/activate
# PowerShell: backend/.venv/Scripts/Activate.ps1
python -m pip install -r backend/requirements.lock
python scripts/generate_secrets.py --write-local-env
cd backend
python -m alembic upgrade head
python -m pytest -q
python -m ruff check .
```

On a fresh installation, run `python -m app.cli_bootstrap ensure-setup-claim-token` from `backend`. Keep the one-time code in your private terminal. Never paste the code into an issue, screenshot or log.

Start the API from the same directory with `python -m uvicorn app.main:app --port 8000`. Open [the health endpoint](http://127.0.0.1:8000/api/v1/health) and check that `database_ok` is true and `live_sending_enabled` is false.

In a second terminal, start at the repository root. Vite proxies API requests to the local backend.

```sh
cd frontend
npm ci
npm run build
npm run dev
```

Open the local URL printed by Vite and visit `/setup`. Enter the one-time code in the setup form. Use fictional data and leave live sending disabled.

For the browser suite activate the backend environment, install the `playwright` version pinned in the backend browser extra, then run `python -m playwright install chromium` and `npm run test:e2e` from frontend. The harness builds the frontend and serves it with an isolated API and simulated mailboxes. On Linux install Chromium system dependencies with `python -m playwright install --with-deps chromium`.

Keep test databases, files and browser artifacts private and disposable. Use the Python lint rules in pyproject.toml, check types with the frontend build and review migrations with tests against an empty database. CI checks integration startup and new setup-script formatting.
