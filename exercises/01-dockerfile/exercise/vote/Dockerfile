FROM python:3.14-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

COPY vote/requirements.txt .
RUN pip install -r requirements.txt

COPY vote/ ./vote/

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

EXPOSE 8080

CMD ["uvicorn", "vote.main:app", "--host", "0.0.0.0", "--port", "8080"]