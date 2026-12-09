FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    AEGIS_ML_DIR=/app/assets

WORKDIR /app

COPY ML/backend/requirements-api.txt ./requirements.txt
RUN pip install --upgrade pip && pip install -r requirements.txt

COPY ML/backend ./backend

ENV PORT=8000
EXPOSE 8000

CMD ["sh", "-c", "python backend/initialize_assets.py && uvicorn backend.main:app --host 0.0.0.0 --port ${PORT}"]
