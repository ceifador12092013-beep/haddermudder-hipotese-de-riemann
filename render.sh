#!/usr/bin/env bash
# Render do vídeo Hipótese de Riemann no Buildkite.
# Roda dentro da imagem oficial do Manim (manimcommunity/manim:stable),
# que já tem Manim, Cairo, Pango e FFmpeg instalados.
set -euo pipefail

cd "$(dirname "$0")"

# Se o zip do projeto estiver na raiz do repositório, extrai ele.
if [ -f "video-riemann-manim.zip" ] && [ ! -f "riemann.py" ]; then
  python3 -m zipfile -e video-riemann-manim.zip .
fi

# Depois de extrair, o código fica em video-riemann-manim/riemann.py
if [ -f "video-riemann-manim/riemann.py" ]; then
  cd video-riemann-manim
fi

manim render -qm --format=mp4 riemann.py RiemannNaoTemMisterio

# Copia o MP4 gerado para a raiz com nome final, para virar artifact.
ORIGEM="$(find media -name 'RiemannNaoTemMisterio.mp4' | head -n 1)"
if [ -z "$ORIGEM" ]; then
  echo "ERRO: MP4 renderizado não encontrado em media/"
  find media -type f || true
  exit 1
fi

# Volta para a raiz do repositório (um nível acima, se entrou na pasta).
if [ "$(basename "$PWD")" = "video-riemann-manim" ]; then
  cp "$ORIGEM" ../hipotese-de-riemann-final.mp4
  ls -lh ../hipotese-de-riemann-final.mp4
else
  cp "$ORIGEM" hipotese-de-riemann-final.mp4
  ls -lh hipotese-de-riemann-final.mp4
fi

echo "Render concluído: hipotese-de-riemann-final.mp4"
