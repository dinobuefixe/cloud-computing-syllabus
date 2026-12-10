# Session 01: first Dockerfile

What the guided practice builds: a single-stage image for the vote service, with the instructions in the order that uses the build cache, and the same file in the wrong order to compare.

| File | What it shows |
|------|---------------|
| `Dockerfile` | `requirements.txt` copied and installed before the code. |
| `Dockerfile.wrong-order` | The code copied before the install, so every code change reinstalls the dependencies. |

The `.dockerignore`, the multi-stage build and the other two services are the exercise.

## Run it

From the root of the repository:

```bash
docker build -t vote:tutorial -f sessions/01-dockerfile/Dockerfile app/vote
docker run --rm -p 5000:8080 vote:tutorial
```

Open http://localhost:5000. The page loads; voting fails because there is no Redis yet (session 03).

Compare the rebuild time after a code change:

```bash
echo "# change" >> app/vote/vote/main.py
time docker build -t vote:tutorial -f sessions/01-dockerfile/Dockerfile app/vote
echo "# change" >> app/vote/vote/main.py
time docker build -t vote:wrong-order -f sessions/01-dockerfile/Dockerfile.wrong-order app/vote
sed -i '/^# change$/d' app/vote/vote/main.py
```

Look at the layers and their size:

```bash
docker history vote:tutorial
docker image ls vote
```
