#!/usr/bin/env bash
# Installe le SDK .NET 10 au démarrage d'une session Claude Code CLOUD uniquement.
# Sur ton PC (CLAUDE_CODE_REMOTE absent), le script ne fait rien.
[ "$CLAUDE_CODE_REMOTE" = "true" ] || exit 0
command -v dotnet >/dev/null 2>&1 && exit 0
SUDO=""; [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && SUDO="sudo -n"
$SUDO apt-get update -qq >/dev/null 2>&1
$SUDO apt-get install -y -qq dotnet-sdk-10.0 >/dev/null 2>&1
if command -v dotnet >/dev/null 2>&1; then
  echo "SDK .NET installé : $(dotnet --version)"
else
  echo "ATTENTION : installation de .NET impossible (apt). Vérifier l'accès réseau de l'environnement." >&2
fi
exit 0
