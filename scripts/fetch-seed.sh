#!/usr/bin/env bash
# Baixa uma cópia dos dados da SWAPI para src/main/resources/seed.
# Depois use swapi.source=seed para o sistema rodar sem depender da rede.
set -euo pipefail

BASE="${SWAPI_BASE:-https://swapi.info/api}"
DIR="$(cd "$(dirname "$0")/.." && pwd)/src/main/resources/seed"
mkdir -p "$DIR"

for resource in starships people planets; do
  curl -fsSL "$BASE/$resource" -o "$DIR/$resource.json"
  echo "Salvo: $DIR/$resource.json"
doneO Yann
