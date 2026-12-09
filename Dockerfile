FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

COPY ML/backend/requirements-api.txt ./requirements.txt
RUN pip install --upgrade pip && pip install -r requirements.txt

# The backend expects these directories at the ML project root.
COPY ML/backend ./backend
COPY ML/dataset ./dataset
COPY ML/models ./models

ENV PORT=8000
EXPOSE 8000

CMD ["sh", "-c", "uvicorn backend.main:app --host 0.0.0.0 --port ${PORT}"]
