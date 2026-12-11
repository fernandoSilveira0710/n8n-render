# n8n para a esteira "Você Sabia em Pixel" — Render (plano free)
#
# Por que multi-stage: a imagem oficial n8n:3.5.6 usa base distroless, que
# NÃO tem gerenciador de pacotes (nem apk, nem apt). Por isso ffmpeg e yt-dlp
# entram como binários prontos, baixados num estágio separado e copiados:
# - ffmpeg: build estático (johnvansickle.com), roda em qualquer Linux x86_64.
# - yt-dlp: binário standalone oficial para Linux (`yt-dlp_linux`, PyInstaller),
#   não precisa de Python. Atenção: o arquivo `yt-dlp` sem sufixo é um
#   zipapp Python e NÃO roda na base distroless (não há python3 lá).
# A esteira precisa dos dois: yt-dlp baixa o vídeo viral quando vem como link
# e ffmpeg monta o Short (tela dividida, legenda queimada).

FROM python:3.13-slim-trixie AS downloader

RUN apt-get update \
 && apt-get install -y --no-install-recommends curl xz-utils ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# ffmpeg estático (o tarball traz ffmpeg e ffprobe no mesmo diretório).
RUN curl -fsSL -o /tmp/ffmpeg.tar.xz https://johnvansickle.com/ffmpeg/releases/ffmpeg-release-amd64-static.tar.xz \
 && mkdir -p /tmp/ffmpeg-static \
 && tar -xJf /tmp/ffmpeg.tar.xz -C /tmp/ffmpeg-static --strip-components=1 \
 && ls /tmp/ffmpeg-static

# yt-dlp standalone para Linux (o arquivo `yt-dlp_linux`, não o `yt-dlp`).
RUN curl -fsSL -o /usr/local/bin/yt-dlp https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_linux \
 && chmod +x /usr/local/bin/yt-dlp

FROM n8nio/n8n:3.5.6

USER root

COPY --from=downloader /tmp/ffmpeg-static/ffmpeg /usr/local/bin/ffmpeg
COPY --from=downloader /tmp/ffmpeg-static/ffprobe /usr/local/bin/ffprobe
COPY --from=downloader /usr/local/bin/yt-dlp /usr/local/bin/yt-dlp

# Confere que os binários rodam na base distroless antes de subir.
RUN chmod +x /usr/local/bin/ffmpeg /usr/local/bin/ffprobe /usr/local/bin/yt-dlp \
 && /usr/local/bin/ffmpeg -version | head -1 \
 && /usr/local/bin/yt-dlp --version

# Volta para o usuário padrão da imagem oficial do n8n.
USER node

# Porta padrão do n8n; no Render ela é sobrescrita por N8N_PORT (ver render.yaml).
EXPOSE 5678
