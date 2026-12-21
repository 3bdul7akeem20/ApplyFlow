# Install a local demo

> **Existing PostgreSQL 17 installation?** Keep using the version 17 Compose file and its original volume mount until you have tested a [major version upgrade](https://www.postgresql.org/docs/current/upgrading.html) and verified a backup and restore. An image update alone cannot migrate the database. Do not remove the existing volume to force startup.
>
> For a fresh installation, PostgreSQL 19 stores the cluster under `/var/lib/postgresql/19/docker`. The Compose file mounts the named volume at `/var/lib/postgresql`, following the [official image guidance](https://github.com/docker-library/docs/blob/master/postgres/content.md#pgdata).

Use a fresh clone in a private directory, with Python 3.12+ and Docker running Linux containers. Check `python --version`, `docker version` and `docker compose version`. Compose v2.24+ supports the optional env-file syntax in the service definitions. Choose an unused project name for each installation to isolate its volumes. The following commands assume the repository root.

```sh
python scripts/init_compose_env.py
docker compose -p applyflow-demo --env-file .env -f deploy/docker-compose.yml config --quiet
docker compose -p applyflow-demo --env-file .env -f deploy/docker-compose.yml up -d --build --wait
docker compose -p applyflow-demo --env-file .env -f deploy/docker-compose.yml ps -a
docker compose -p applyflow-demo --env-file .env -f deploy/docker-compose.yml exec backend python -m app.cli_bootstrap ensure-setup-claim-token
```

The generator creates the DB password, connection URL, session secret and Fernet key. It refuses to overwrite an existing file. Restrict access to your OS account. Keep the setup code in your private console. On an unclaimed installation open [setup](http://localhost:8180/setup). Refresh [health](http://localhost:8180/api/v1/health) to confirm the proxy reaches the API. Use a fictional profile and the demo batch first.

Alembic upgrades the DB before the worker and API start. An exited migration container with code zero is expected. To stop the demo while retaining volumes:

```sh
docker compose -p applyflow-demo --env-file .env -f deploy/docker-compose.yml down
```

The Windows bootstrapper also supports Docker and a local Python/Vite mode. It maintains its own private bootstrap state. Use the same installation method and project name when restarting an existing workspace. [Troubleshooting](troubleshooting.md)
The Windows launcher defaults to the applyflow-global Compose project. For a parallel evaluation on an existing host, use the named applyflow-demo commands above.
