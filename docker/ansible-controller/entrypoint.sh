#!/usr/bin/env bash
# Klucze z Windowsa (C:\Users\<user>\.ssh) są montowane tylko do odczytu w /mnt/ssh.
# SSH odrzuca klucze z uprawnieniami 777 (tak je widać z Windowsa), więc kopiujemy je
# do ~/.ssh i ustawiamy 600. Plik "config" z Windowsa pomijamy (ścieżki C:\... nie działają w Linuxie).
set -euo pipefail

if [ -d /mnt/ssh ]; then
  for f in /mnt/ssh/*; do
    [ -f "$f" ] || continue
    name="$(basename "$f")"
    [ "$name" = "config" ] && continue
    cp "$f" "$HOME/.ssh/$name"
    chmod 600 "$HOME/.ssh/$name"
  done
  chmod 700 "$HOME/.ssh"
fi

exec "$@"
