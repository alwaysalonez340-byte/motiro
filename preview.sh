#!/usr/bin/env bash
# Inicia um servidor HTTP simples para visualizar localmente
PORT=8000
DIR="$(dirname "$0")"
cd "$DIR" || exit 1
echo "Iniciando servidor em http://localhost:${PORT} (Ctrl+C para parar)"
python3 -m http.server ${PORT}
