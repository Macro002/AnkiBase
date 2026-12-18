#!/bin/sh
# Runs AnkiBase as an ordinary user, not root (#16).
#
# The container starts as root only to make /data that user's: volumes from before this
# change (and new bind mounts) belong to root. PUID / PGID choose the user (default 1000),
# e.g. to match the owner of ./data on the host. Started as another user already
# (`user:` in compose), it runs as that user and leaves /data alone.
set -eu
mkdir -p /data/app /data/anki 2>/dev/null || true

if [ "$(id -u)" = 0 ]; then
  uid="${PUID:-1000}"
  gid="${PGID:-1000}"
  # Only what isn't theirs yet, so restarts with a big collection stay quick.
  find /data /home/ankibase \( ! -user "$uid" -o ! -group "$gid" \) -exec chown -h "$uid:$gid" {} +
  export HOME=/home/ankibase
  exec setpriv --reuid="$uid" --regid="$gid" --clear-groups "$@"
fi
exec "$@"
