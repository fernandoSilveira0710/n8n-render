# n8n para a esteira "Você Sabia em Pixel" — Render (plano free)
#
# Estratégia: base node:22-alpine (com apk) + n8n instalado via npm.
# Por que: as imagens oficiais n8nio/n8n (3.5.6 e 1.123.106) usam base
# mínima endurecida, sem gerenciador de pacotes — ffmpeg e yt-dlp não
# instalam nem rodam nelas (testado: 4 deploys falharam, apk inexistente
# na 1.123.106 e glibc mínima sem dladdr1 na 3.5.6).
# Aqui a base é nossa: apk existe, python3 existe, tudo instala normal.
# A esteira precisa de ffmpeg e yt-dlp: yt-dlp baixa o vídeo viral quando
# ele vem como link e ffmpeg monta o Short (tela dividida, legenda queimada).

FROM node:22-alpine

# ffmpeg + python3/pip + tini (para o n8n desligar direito).
RUN apk add --no-cache ffmpeg python3 py3-pip tini

# yt-dlp via pip. O --break-system-packages é necessário porque o pip do
# Alpine marca o ambiente como gerenciado externamente (PEP 668).
RUN python3 -m pip install --break-system-packages --no-cache-dir yt-dlp

# n8n via npm, pinado na 1.123.106.
RUN npm install -g n8n@1.123.106

# Confere que tudo roda antes de subir.
RUN ffmpeg -version | head -1 && yt-dlp --version && n8n --version

# Clipes de reação da Bip (base 30s + 5 cenas + outro), usados pelo nó de
# montagem do Short (ffmpeg) em /tmp/esteira/. Vão dentro da imagem porque
# o Render free não tem disco persistente nem acesso SSH para copiar depois.
COPY esteira/ /tmp/esteira/
RUN ls -la /tmp/esteira/

WORKDIR /home/node
ENV N8N_USER_FOLDER=/home/node/.n8n

# Porta padrão do n8n; no Render ela é sobrescrita por N8N_PORT (ver render.yaml).
EXPOSE 5678

ENTRYPOINT ["tini", "--"]
CMD ["n8n", "start"]
