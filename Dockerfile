# n8n para a esteira "Você Sabia em Pixel" — Render (plano free)
#
# Versão pinada: n8nio/n8n:1.123.106 (linha 1.x, base Alpine).
# Por que não a 3.x: a imagem 3.5.6 usa base distroless — sem gerenciador de
# pacotes e com uma glibc mínima que não roda nem o yt-dlp standalone
# (falta o símbolo dladdr1, erro visto no deploy). Na 1.x Alpine, ffmpeg e
# yt-dlp instalam normalmente com apk + pip.
# A esteira precisa dos dois: yt-dlp baixa o vídeo viral quando vem como link
# e ffmpeg monta o Short (tela dividida, legenda queimada).

FROM n8nio/n8n:1.123.106

USER root

# ffmpeg + python3/pip (o yt-dlp roda em Python).
RUN apk add --no-cache ffmpeg python3 py3-pip

# yt-dlp via pip. O --break-system-packages é necessário porque o pip do
# Alpine marca o ambiente como gerenciado externamente (PEP 668).
RUN python3 -m pip install --break-system-packages --no-cache-dir yt-dlp

# Confere que os dois rodam antes de subir.
RUN ffmpeg -version | head -1 && yt-dlp --version

# Volta para o usuário padrão da imagem oficial do n8n.
USER node

# Porta padrão do n8n; no Render ela é sobrescrita por N8N_PORT (ver render.yaml).
EXPOSE 5678
