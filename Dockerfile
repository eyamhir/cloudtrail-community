FROM node:22-alpine AS source
WORKDIR /source
COPY cloudtrail-source.tar.gz /tmp/cloudtrail-source.tar.gz
RUN tar -xzf /tmp/cloudtrail-source.tar.gz

FROM node:22-alpine AS frontend
WORKDIR /build
COPY --from=source /source/frontend/package.json ./
RUN npm install --no-audit --no-fund
COPY --from=source /source/frontend/ ./
RUN npm run build

FROM python:3.12-slim
RUN apt-get update && apt-get install -y --no-install-recommends tesseract-ocr-eng tesseract-ocr-fra tesseract-ocr && rm -rf /var/lib/apt/lists/*
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PORT=8000 REQUIRE_APP_LOGIN=true
WORKDIR /app
COPY --from=source /source/backend/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
COPY --from=source /source/backend/app ./app
COPY --from=frontend /build/dist ./web
RUN useradd --system --create-home cloudtrail && chown cloudtrail /app
USER cloudtrail
EXPOSE 8000
CMD ["sh", "-c", "exec uvicorn app.main:app --host 0.0.0.0 --port \"${PORT}\""]
