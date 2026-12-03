#!/usr/bin/env sh
# Aplica as migrations pendentes e então sobe a API.
#
# `migrate deploy` só aplica migrations que JÁ EXISTEM no repositório. Nunca use
# `migrate dev` aqui: ele gera migration nova a partir do schema e, se o banco
# divergir, propõe reset — apagando o ledger, que é o ativo do sistema.
set -eu

echo "[entrypoint] aplicando migrations..."
npx prisma migrate deploy

echo "[entrypoint] iniciando API"
exec "$@"
