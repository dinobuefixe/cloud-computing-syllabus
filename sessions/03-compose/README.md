# Session 03: two services with Compose

What the guided practice builds: the vote service and Redis, with a healthcheck on Redis and vote starting only when Redis is healthy. Votes go to Redis and stay there, because the worker, PostgreSQL and result are the exercise.

| File | What it shows |
|------|---------------|
| `compose.yaml` | `build` from the session 01 Dockerfile, `healthcheck` with `redis-cli ping`, `depends_on` with `condition: service_healthy`, one published port. |

## Run it

From this folder:

```bash
docker compose up -d --build
docker compose ps
```

Open http://localhost:5000 and vote. The vote is in the Redis list `votes`:

```bash
docker compose exec redis redis-cli lrange votes 0 -1
```

Try to scale vote and read the error:

```bash
docker compose up -d --scale vote=3
```

Three containers cannot all publish port 5000 on the same machine. Choosing what to do about it is part of the exercise.

Stop and remove everything, volumes included:

```bash
docker compose down -v
```
