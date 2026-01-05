FROM python:3.13-alpine AS base

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

COPY requirements.txt requirements.prod.txt ./

RUN python -m pip install --upgrade pip \
 && pip install -r requirements.txt \
 && pip install -r requirements.prod.txt

FROM python:3.13-alpine AS production

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app


RUN addgroup -S app && adduser -S app -G app

COPY --from=base /usr/local /usr/local
COPY . .

RUN chown -R app:app /app
USER app

EXPOSE 8000

CMD ["python", "-m", "gunicorn", "linkedoutbackend.asgi:application", "-k", "uvicorn_worker.UvicornWorker", "--bind", "0.0.0.0:8000"]