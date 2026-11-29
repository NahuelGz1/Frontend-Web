#!/usr/bin/env bash
set -euo pipefail

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$project_dir"

if [[ ! -f .env.docker ]]; then
  printf 'Falta .env.docker. Copialo desde .env.docker.example y configurá sus valores.\n' >&2
  exit 1
fi

compose=(docker compose --env-file .env.docker -f compose.yaml -f compose.dev.yaml)
action="${1:-up}"

case "$action" in
  up)
    if [[ ! -f ../Backend_Api/app/db/catalogo_servicios.sql ]]; then
      printf 'Falta ../Backend_Api/app/db/catalogo_servicios.sql, requerido por compose.yaml.\n' >&2
      printf 'Actualizá Backend_Api a una rama que incluya ese archivo (actualmente develop).\n' >&2
      exit 1
    fi
    "${compose[@]}" up --build -d
    ;;
  logs)
    "${compose[@]}" logs -f
    ;;
  stop)
    "${compose[@]}" down
    ;;
  *)
    printf 'Uso: %s [up|logs|stop]\n' "$0" >&2
    exit 2
    ;;
esac
