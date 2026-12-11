# n8n no Render (plano grátis) — Você Sabia em Pixel

Este repo sobe o **n8n** no plano gratuito do Render para rodar a esteira do
canal **Você Sabia em Pixel**: o vídeo viral entra no formulário e a esteira
devolve 3 Shorts prontos — BR, EN e ES — com o Nando apontando embaixo.

O `Dockerfile` parte da imagem `node:22-alpine` (com `apk`) e instala o
n8n via npm, pinado na `1.123.106`, mais `ffmpeg` (montagem dos Shorts) e
`yt-dlp` (download do vídeo viral quando ele vem como link) com `apk` +
`pip`. As imagens oficiais `n8nio/n8n` (3.5.6 e 1.123.106) não servem
aqui: a base delas é mínima endurecida, sem gerenciador de pacotes e com
uma glibc que não roda o yt-dlp — testado, 4 deploys falharam.

## Arquivos

| Arquivo | O quê |
|---|---|
| `Dockerfile` | Base `node:22-alpine` + n8n `1.123.106` via npm + ffmpeg + yt-dlp |
| `render.yaml` | Blueprint do Render: web service grátis, runtime Docker |
| `README.md` | Este arquivo |

O workflow da esteira (`workflow-voce-sabia-em-pixel.json`) **não** mora aqui:
ele é importado dentro do n8n depois do deploy (Workflows → Import from file).

## Como deployar

1. No painel do Render: **New → Blueprint** (ou New → Web Service →
   Build and deploy from a Git repository) e conecta este repo.
2. O Render cria o serviço `n8n-voce-sabia-em-pixel` e faz o primeiro deploy
   (o build baixa a imagem do n8n e instala ffmpeg + yt-dlp; leva alguns
   minutos na primeira vez).
3. Depois do deploy, preenche as variáveis que ficaram pendentes (abaixo).
4. Abre a URL do serviço, entra com o login básico e importa o workflow da
   esteira.

## Variáveis para preencher no painel (Environment)

Estas já vêm com valor no `render.yaml` e não precisam de nada:

- `N8N_PORT=10000`, `TZ=America/Sao_Paulo`, `N8N_BASIC_AUTH_ACTIVE=true`,
  `N8N_PROTOCOL=https`.

Estas precisam ser preenchidas à mão no painel do Render, depois do primeiro
deploy — não há valor padrão e nenhuma senha foi inventada aqui:

| Variável | Preencher com |
|---|---|
| `N8N_BASIC_AUTH_USER` | O usuário do login do n8n (ex.: `fernando`) |
| `N8N_BASIC_AUTH_PASSWORD` | Uma senha forte, só tua |
| `WEBHOOK_URL` | A URL pública do serviço, ex.: `https://n8n-voce-sabia-em-pixel.onrender.com` |
| `N8N_HOST` | Só o host, sem `https://`, ex.: `n8n-voce-sabia-em-pixel.onrender.com` |

Depois de preencher, salva — o Render reinicia o serviço sozinho.

## Limitações honestas do plano grátis

- **O serviço dorme** após ~15 min sem uso. Na primeira chamada depois de
  dormindo ele demora ~1 min para acordar (cold start). Para a rotina de
  2 vídeos por dia, está ótimo — é só esperar o primeiro acesso acordar.
- **Não há disco persistente no plano grátis.** Os dados do n8n (workflows,
  credenciais, histórico de execuções) ficam no SQLite dentro do container
  e **se perdem num restart ou redeploy**. Para o piloto está ótimo, mas se
  a esteira virar rotina diária, o ideal depois é o plano **Starter**
  (com disco persistente) ou um Postgres externo.
- Por isso: **exporta o workflow sempre que mexer nele** (Workflows → ... →
  Download) e guarda o JSON num lugar seguro.

## Depois do deploy

1. Importa o workflow da esteira no n8n.
2. Cria as credenciais: OpenAI, DeepL, ElevenLabs, Google Drive, Google
   Sheets e Telegram (o guia da esteira lista cada uma).
3. Gera o clipe base do Nando 1 vez e aponta o caminho na esteira.
4. Roda o piloto: 1 vídeo viral → 3 Shorts → aprova o modelo.
