#!/bin/sh
echo "Raising anchor..."
if [ ! -r "$SHIP_CONFIG" ]; then
  echo "FATAL: cannot read the ship's configuration. Refusing to sail." >&2
  exit 78
fi
. "$SHIP_CONFIG"
exec python ghost.py
