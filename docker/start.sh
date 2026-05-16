#!/bin/bash
set -e

PLUTO_DIR="$WINEPREFIX/drive_c/users/container/AppData/Local/Plutonium"
GAME_PATH="${GAME_PATH:-/game}"

echo "========================================"
echo " Plutonium T6 Docker Server"
echo " Server name: ${SERVER_NAME:-Unnamed Server}"
echo " Game mode: ${GAME_MODE:-t6mp}"
echo " Port: ${SERVER_PORT:-4976}"
echo " Config: ${SERVER_CONFIG:-dedicated.cfg}"
echo " Game path: $GAME_PATH"
echo "========================================"

if [ -z "$SERVER_KEY" ] || [ "$SERVER_KEY" = "CHANGE_ME" ]; then
  echo "ERROR: SERVER_KEY is not configured."
  echo "Create your own Plutonium server key and set it in .env."
  exit 1
fi

SERVER_PORT="${SERVER_PORT:-4976}"
SERVER_CONFIG="${SERVER_CONFIG:-dedicated.cfg}"
GAME_MODE="${GAME_MODE:-t6mp}"

mkdir -p "$PLUTO_DIR"
mkdir -p "$PLUTO_DIR/storage/t6"
mkdir -p "$PLUTO_DIR/storage/t6/raw"
mkdir -p "$PLUTO_DIR/storage/t6/players"
mkdir -p "$PLUTO_DIR/storage/t6/gamesettings"
mkdir -p "$PLUTO_DIR/storage/t6/scripts"
mkdir -p "$PLUTO_DIR/storage/t6/scripts/mp"

mkdir -p "$GAME_PATH/logs"
mkdir -p "$GAME_PATH/storage/t6"
mkdir -p "$GAME_PATH/storage/t6/raw"
mkdir -p "$GAME_PATH/storage/t6/players"
mkdir -p "$GAME_PATH/storage/t6/gamesettings"
mkdir -p "$GAME_PATH/storage/t6/scripts"
mkdir -p "$GAME_PATH/storage/t6/scripts/mp"
mkdir -p "$GAME_PATH/players"

echo "Copying Plutonium files..."
if [ ! -d "/plutonium" ] || [ -z "$(ls -A /plutonium 2>/dev/null)" ]; then
  echo "ERROR: /plutonium is empty."
  echo "Mount your own Plutonium local app data folder to ./plutonium."
  exit 1
fi

cp -r /plutonium/* "$PLUTO_DIR/" || true

echo "Checking game executable..."
if [ "$GAME_MODE" = "t6mp" ]; then
  REQUIRED_EXE="$GAME_PATH/t6mp.exe"
elif [ "$GAME_MODE" = "t6zm" ]; then
  REQUIRED_EXE="$GAME_PATH/t6zm.exe"
else
  echo "ERROR: Unknown GAME_MODE: $GAME_MODE"
  exit 1
fi

if [ ! -f "$REQUIRED_EXE" ]; then
  echo "ERROR: Missing $REQUIRED_EXE"
  echo "Mount your own BO2/T6 game files to ./game."
  exit 1
fi

BOOTSTRAPPER="$(find "$PLUTO_DIR" -iname "plutonium-bootstrapper-win32.exe" | head -n 1)"

if [ -z "$BOOTSTRAPPER" ]; then
  echo "ERROR: plutonium-bootstrapper-win32.exe not found."
  echo "Copy your own Plutonium folder into ./plutonium."
  exit 1
fi

echo "Bootstrapper found:"
echo "$BOOTSTRAPPER"

echo "Copying server config..."
if [ ! -f "/server-config/${SERVER_CONFIG}" ]; then
  echo "ERROR: Missing /server-config/${SERVER_CONFIG}"
  exit 1
fi

cp "/server-config/${SERVER_CONFIG}" "$PLUTO_DIR/storage/t6/${SERVER_CONFIG}"
cp "/server-config/${SERVER_CONFIG}" "$PLUTO_DIR/storage/t6/raw/${SERVER_CONFIG}"
cp "/server-config/${SERVER_CONFIG}" "$PLUTO_DIR/storage/t6/players/${SERVER_CONFIG}"

cp "/server-config/${SERVER_CONFIG}" "$GAME_PATH/${SERVER_CONFIG}"
cp "/server-config/${SERVER_CONFIG}" "$GAME_PATH/storage/t6/${SERVER_CONFIG}"
cp "/server-config/${SERVER_CONFIG}" "$GAME_PATH/storage/t6/raw/${SERVER_CONFIG}"
cp "/server-config/${SERVER_CONFIG}" "$GAME_PATH/storage/t6/players/${SERVER_CONFIG}"
cp "/server-config/${SERVER_CONFIG}" "$GAME_PATH/players/${SERVER_CONFIG}"

if [ -d "/server-config/gamesettings" ]; then
  echo "Copying gamesettings..."
  cp -r /server-config/gamesettings/* "$PLUTO_DIR/storage/t6/gamesettings/" || true
  cp -r /server-config/gamesettings/* "$PLUTO_DIR/storage/t6/raw/" || true
  cp -r /server-config/gamesettings/* "$PLUTO_DIR/storage/t6/" || true

  cp -r /server-config/gamesettings/* "$GAME_PATH/storage/t6/gamesettings/" || true
  cp -r /server-config/gamesettings/* "$GAME_PATH/storage/t6/raw/" || true
  cp -r /server-config/gamesettings/* "$GAME_PATH/storage/t6/" || true
fi

if [ -d "/server-config/scripts" ]; then
  echo "Copying GSC scripts..."
  cp -r /server-config/scripts/* "$PLUTO_DIR/storage/t6/scripts/" || true
  cp -r /server-config/scripts/* "$GAME_PATH/storage/t6/scripts/" || true
fi

echo "Starting Xvfb..."
Xvfb :99 -screen 0 1024x768x16 &
sleep 2

echo "Changing to Plutonium directory..."
cd "$PLUTO_DIR"

echo "Starting dedicated server..."
wine "$BOOTSTRAPPER" "$GAME_MODE" "$GAME_PATH" -dedicated \
  +set key "$SERVER_KEY" \
  +set fs_game "" \
  +set net_port "$SERVER_PORT" \
  +exec "$SERVER_CONFIG" \
  +map_rotate
