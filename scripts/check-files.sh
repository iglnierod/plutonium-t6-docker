#!/usr/bin/env bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Checking required folders..."

if [ ! -d "$ROOT_DIR/game" ]; then
  echo "Missing ./game"
  exit 1
fi

if [ ! -d "$ROOT_DIR/plutonium" ]; then
  echo "Missing ./plutonium"
  exit 1
fi

if [ ! -f "$ROOT_DIR/game/t6mp.exe" ]; then
  echo "Missing ./game/t6mp.exe"
  exit 1
fi

if ! find "$ROOT_DIR/plutonium" -iname "plutonium-bootstrapper-win32.exe" | grep -q .; then
  echo "Missing plutonium-bootstrapper-win32.exe inside ./plutonium"
  exit 1
fi

echo "Basic checks passed."
