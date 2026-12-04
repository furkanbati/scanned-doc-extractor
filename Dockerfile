FROM python:3.12-slim AS base

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends tesseract-ocr \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt ./

RUN --mount=type=cache,target=/root/.cache/pip \
    pip install --upgrade pip \
    && pip install -r requirements.txt

# The test container (docker compose --profile test): the API's packages plus
# the test packages. It mounts the repository, so it copies no code.
FROM base AS test

COPY requirements-dev.txt ./

RUN --mount=type=cache,target=/root/.cache/pip \
    pip install -r requirements-dev.txt

# The API image, published to ghcr.io (.github/workflows/publish.yml). It is the
# last stage, so a plain `docker build .` builds it.
FROM base AS app

COPY . .

EXPOSE 8000

CMD ["uvicorn", "api:app", "--host", "0.0.0.0", "--port", "8000"]
