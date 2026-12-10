# Session 01 tutorial: a first Dockerfile for the vote service.
# Build it from the root of the repository:
#   docker build -t vote:tutorial -f sessions/01-dockerfile/Dockerfile app/vote
FROM python:3.14-slim

WORKDIR /app

# Dependencies first: this layer is rebuilt only when requirements.txt changes.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Code last: changing the code in vote/ rebuilds only this layer and the ones after it.
COPY . .

ENV REDIS_HOST=redis
EXPOSE 8080
CMD ["uvicorn", "vote.main:app", "--host", "0.0.0.0", "--port", "8080", "--workers", "2"]
