#!/usr/bin/env bash
# Build the reactive todo app to wasm. Needs machin v0.57.0+ (ptr_str, for text
# input) and zig (the C->wasm compiler).
set -euo pipefail
cd "$(dirname "$0")"
MACHIN="${MACHIN:-machin}"

"$MACHIN" encode reactive.src app.src > app.mfl
"$MACHIN" build app.mfl --target wasm -o app.wasm

echo "built ./app.wasm ($(wc -c < app.wasm) bytes)"
echo "serve with:  python3 -m http.server 8000   then open http://localhost:8000/"
