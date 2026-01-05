FROM python:3.13-alpine AS base

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

COPY requirements/base.txt requirements/production.txt /app/requirements/

RUN python -m pip install --upgrade pip \
 && pip install -r /app/requirements/base.txt \
 && pip install -r /app/requirements/production.txt


FROM python:3.13-alpine AS production

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app
RUN addgroup -S app && adduser -S app -G app

COPY --from=base /usr/local /usr/local
COPY .. /app

COPY docker/scripts/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh && chown -R app:app /app

RUN mkdir -p /app/staticfiles
RUN mkdir -p /app/media
RUN chown -R app:app /app/staticfiles /app/media

USER app
ENTRYPOINT ["/entrypoint.sh"]

EXPOSE 8000

CMD ["python", "-m", "gunicorn", "linkedoutbackend.asgi:application", "-k", "uvicorn.workers.UvicornWorker", "--bind", "0.0.0.0:8000"]
