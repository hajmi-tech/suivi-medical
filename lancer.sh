#!/usr/bin/env bash
# Lance Suivi médical sur Mac ou Linux (serveur local, rien n'est exposé sur le réseau).
cd "$(dirname "$0")"
PORT=8765
URL="http://localhost:$PORT/index.html"
if ! curl -s -o /dev/null "$URL"; then
  python3 -m http.server $PORT --bind 127.0.0.1 >/dev/null 2>&1 &
  sleep 1
fi
if [ "$(uname)" = "Darwin" ]; then open "$URL"; else xdg-open "$URL" >/dev/null 2>&1; fi
