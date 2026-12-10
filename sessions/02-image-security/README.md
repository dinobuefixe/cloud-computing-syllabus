# Session 02: what is wrong with this image

The starting point of the demonstration: an image of the result service that runs as root, carries a secrets file and is built on an old, full base image. The session finds each problem; the exercise fixes them in your own images.

| File | What it shows |
|------|---------------|
| `Dockerfile.bad` | `FROM node:20`, no `USER`, `COPY . .` with no `.dockerignore`, one stage. |
| `example-secrets.env` | Fake credentials, copied into the build context as `.env`. |

## Run it

From the root of the repository:

```bash
cp sessions/02-image-security/example-secrets.env app/result/.env
docker build -t result:bad -f sessions/02-image-security/Dockerfile.bad app/result
```

Who runs the process:

```bash
docker run --rm result:bad id
```

The secrets went into the image:

```bash
docker run --rm result:bad cat /app/.env
```

Vulnerabilities, only those with a fix available:

```bash
trivy image --severity CRITICAL,HIGH --ignore-unfixed result:bad
```

Clean up the fake secrets file so it does not end up in your own images:

```bash
rm app/result/.env
```
