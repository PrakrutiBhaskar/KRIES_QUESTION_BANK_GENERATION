# Backend image for Render / Railway / Fly. Build context = repo root.
FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1
WORKDIR /app

# Lean install: PDF export uses the pip-only fpdf2/ReportLab renderers
# (Kannada/Hindi fonts are bundled in backend/assets/fonts). WeasyPrint is optional.
COPY requirements.txt ./requirements.txt
COPY backend/requirements.txt ./backend/requirements.txt
RUN pip install -r requirements.txt -r backend/requirements.txt

COPY . .

WORKDIR /app/backend
EXPOSE 10000

# Checks DATABASE_URL, applies migrations, then serves. Render injects $PORT.
CMD ["sh", "/app/start.sh"]
