#!/usr/bin/env bash
set -euo pipefail

SOLC_BIN="${SOLC_BIN:-solc}"
OUT_DIR="${OUT_DIR:-build}"

if ! command -v "$SOLC_BIN" >/dev/null 2>&1; then
  echo "solc not found: $SOLC_BIN" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
if ! "$SOLC_BIN" --bin --abi BatchSender.sol -o "$OUT_DIR" --overwrite; then
  echo "compilation failed" >&2
  exit 2
fi

echo "wrote artifacts to $OUT_DIR"
