#!/usr/bin/env bash
# Checks the Docker (HTTP API) example from the README.
#
# Usage: e2e/docker-smoke.sh <path to military-extension.mjs>
# Env: IMAGE (default tooleks/shevchenko), PORT (default 3000).
set -euo pipefail

extension_path="$(realpath "${1:-dist/military-extension.mjs}")"
image="${IMAGE:-tooleks/shevchenko}"
port="${PORT:-3000}"
name="shevchenko-e2e-$$"

extensions_dir="$(mktemp -d)"
cp "$extension_path" "$extensions_dir/military-extension.mjs"
chmod -R a+rX "$extensions_dir"

cleanup() {
  docker logs "$name" 2>&1 | tail -20 || true
  docker rm -f "$name" >/dev/null 2>&1 || true
  rm -rf "$extensions_dir"
}
trap cleanup EXIT

docker run --pull always --name "$name" -p "$port:3000" -v "$extensions_dir":/app/extensions:ro -d "$image" >/dev/null

info=""
for _ in $(seq 1 30); do
  if info="$(curl -fsS "http://localhost:$port/")"; then break; fi
  sleep 1
done
echo "GET /: $info"

echo "$info" | jq -e '.extensions == [{"name":"military-extension.mjs","fieldNames":["militaryRank","militaryAppointment"]}]' >/dev/null \
  || { echo "Extension was not loaded" >&2; exit 1; }

output="$(curl -fsS -X POST "http://localhost:$port/genitive" -H 'Content-Type: application/json' -d '{
  "gender": "masculine",
  "militaryAppointment": "помічник гранатометника",
  "militaryRank": "солдат",
  "familyName": "Шевченко",
  "givenName": "Тарас",
  "patronymicName": "Григорович"
}')"
echo "POST /genitive: $output"

echo "$output" | jq -e '. == {
  "givenName": "Тараса",
  "patronymicName": "Григоровича",
  "familyName": "Шевченка",
  "militaryRank": "солдата",
  "militaryAppointment": "помічника гранатометника"
}' >/dev/null || { echo "Unexpected response" >&2; exit 1; }

echo "Docker example: OK"
