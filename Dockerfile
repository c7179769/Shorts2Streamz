FROM python:3.12-slim

# ffmpeg cuts the clips; deno is the JavaScript runtime yt-dlp needs for YouTube
RUN apt-get update \
 && apt-get install -y --no-install-recommends ffmpeg curl unzip ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL https://deno.land/install.sh | DENO_INSTALL=/usr/local sh

WORKDIR /srv
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app ./app

ENV DATA_DIR=/data PORT=8080
RUN mkdir -p /data
EXPOSE 8080

# yt-dlp breaks whenever YouTube changes something, so update it on every start
CMD ["sh", "-c", "pip install -q -U 'yt-dlp[default]' || true; exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT}"]
