# n8n para a esteira "Você Sabia em Pixel" — Render (plano free)
#
# Base: imagem oficial do n8n, pinada na versão estável 3.5.6 (dez/2026).
# A esteira precisa de ffmpeg (montar os Shorts) e de yt-dlp (baixar o
# vídeo viral quando ele vem como link) — nenhum dos dois vem na imagem
# oficial, por isso são instalados aqui.
FROM n8nio/n8n:3.5.6

USER root

# ffmpeg + python3/pip (o yt-dlp roda em Python).
RUN apk add --no-cache ffmpeg python3 py3-pip

# yt-dlp via pip. O --break-system-packages é necessário porque o pip do
# Alpine marca o ambiente como gerenciado externamente (PEP 668).
RUN python3 -m pip install --break-system-packages --no-cache-dir yt-dlp

# Volta para o usuário padrão da imagem oficial do n8n.
USER node

# Porta padrão do n8n; no Render ela é sobrescrita por N8N_PORT (ver render.yaml).
EXPOSE 5678
