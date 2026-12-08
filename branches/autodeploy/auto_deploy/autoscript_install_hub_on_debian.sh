#!/bin/bash

set -e

# === VARIABLES ===
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
SOURCES_DIR="$REPO_ROOT/sources"
DEPLOY_DIR="/opt/hub_multimedia"
DEPLOY_ENV="$DEPLOY_DIR/.env"
SERVER_IP=$(hostname -I | awk '{print $1}')

# Lit la valeur d'une variable dans le .env de déploiement
get_env() {
  grep -E "^$1=" "$DEPLOY_ENV" | tail -n 1 | cut -d= -f2- | tr -d '\r'
}

echo "🚀 Déploiement du Hub Multimédia sur Debian 13 (Trixie)"
echo "-------------------------------------------"

# --- 0. Vérification des droits root ---
if [ "$EUID" -ne 0 ]; then
  echo "❌ Ce script doit être exécuté en root (sudo)."
  exit 1
fi

# --- 1. Préparation du fichier .env ---
# Priorité : sources/.env du dépôt > .env déjà déployé > copie de .env.example
echo "📄 Préparation du fichier .env..."
mkdir -p "$DEPLOY_DIR"

if [ -f "$SOURCES_DIR/.env" ]; then
  cp "$SOURCES_DIR/.env" "$DEPLOY_ENV"
  echo "✔ .env copié depuis $SOURCES_DIR"
elif [ -f "$DEPLOY_ENV" ]; then
  echo "✔ Fichier .env existant conservé ($DEPLOY_ENV)"
else
  cp "$SOURCES_DIR/.env.example" "$DEPLOY_ENV"
  echo "⚠️  Aucun fichier .env trouvé : $DEPLOY_ENV a été créé à partir de .env.example."
  echo "   Remplis-le (VPN, PUID/PGID, serveur multimédia...) puis relance ce script."
  exit 1
fi

if grep -q '\*Add_' "$DEPLOY_ENV"; then
  echo "❌ Le fichier $DEPLOY_ENV contient encore des valeurs à remplacer (*Add_...*) :"
  grep -n '\*Add_' "$DEPLOY_ENV" | cut -d= -f1
  exit 1
fi

# --- 2. Choix du serveur multimédia (Plex ou Jellyfin) ---
PROFILES="$(get_env COMPOSE_PROFILES)"
if [[ ",$PROFILES," != *",plex,"* && ",$PROFILES," != *",jellyfin,"* ]]; then
  echo ""
  echo "🎬 Quel serveur multimédia veux-tu installer ?"
  echo "   1) Jellyfin"
  echo "   2) Plex (+ Tautulli)"
  read -r -p "Ton choix [1] : " CHOICE
  case "$CHOICE" in
    2) MEDIA_SERVER="plex" ;;
    *) MEDIA_SERVER="jellyfin" ;;
  esac
  PROFILES="${PROFILES:+$PROFILES,}$MEDIA_SERVER"
  if grep -q '^COMPOSE_PROFILES=' "$DEPLOY_ENV"; then
    sed -i "s|^COMPOSE_PROFILES=.*|COMPOSE_PROFILES=$PROFILES|" "$DEPLOY_ENV"
  else
    printf '\nCOMPOSE_PROFILES=%s\n' "$PROFILES" >> "$DEPLOY_ENV"
  fi
fi

has_profile() { [[ ",$PROFILES," == *",$1,"* ]]; }

if has_profile plex && has_profile jellyfin; then
  echo "❌ COMPOSE_PROFILES contient à la fois plex et jellyfin : choisis l'un des deux."
  exit 1
fi
echo "✔ Profils sélectionnés : $PROFILES"

PUID="$(get_env PUID)"; PUID="${PUID:-1000}"
PGID="$(get_env PGID)"; PGID="${PGID:-1000}"
MEDIA_DIR="$(get_env MEDIA_DIR)"; MEDIA_DIR="${MEDIA_DIR:-/data/downloads}"
MEDIA_DIR2="$(get_env MEDIA_DIR2)"; MEDIA_DIR2="${MEDIA_DIR2:-/data/orphaned}"

# --- 3. Mise à jour du système ---
echo "📦 Mise à jour du système..."
apt update && apt upgrade -y

# --- 4. Installation des prérequis ---
echo "📦 Installation des prérequis..."
apt install -y ca-certificates curl gnupg

# --- 5. Installation de Docker ---
if command -v docker &> /dev/null; then
  echo "✔ Docker est déjà installé ($(docker --version))"
else
  echo "🐳 Installation de Docker..."
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
  chmod a+r /etc/apt/keyrings/docker.asc

  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
    https://download.docker.com/linux/debian \
    $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
    | tee /etc/apt/sources.list.d/docker.list > /dev/null

  apt update
  apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

  echo "✔ Docker installé"
fi

systemctl enable docker
systemctl start docker

# --- 6. Création de l'arborescence des configs ---
echo "📁 Création des dossiers de configuration..."
CONFIG_DIRS=(
  /app/gluetun/config
  /app/qbittorrent/config
  /app/prowlarr/config
  /app/sonarr/config
  /app/radarr/config
  /app/lidarr/config
  /app/bazarr/config
  /app/seerr/config
  /app/flaresolverr/config
  /app/cleanuparr/config
)
has_profile plex      && CONFIG_DIRS+=(/app/plex/config /app/tautulli/config)
has_profile jellyfin  && CONFIG_DIRS+=(/app/jellyfin/config /app/jellyfin/cache)
has_profile portainer && CONFIG_DIRS+=(/app/portainer/config)
has_profile renamarr  && CONFIG_DIRS+=(/app/renamarr/data /app/renamarr/duplicates)
mkdir -p "${CONFIG_DIRS[@]}"

# Renamarr monte un FICHIER de config : il doit exister avant le démarrage
# (sinon Docker crée un dossier à la place)
if has_profile renamarr && [ ! -f /app/renamarr/config.yaml ]; then
  cp "$SOURCES_DIR/renamarr/config.yaml.example" /app/renamarr/config.yaml
  echo "✔ /app/renamarr/config.yaml créé depuis le modèle (mode aperçu / dry_run activé)"
fi

# --- 7. Création des dossiers de données ---
echo "📁 Création des dossiers de données..."
mkdir -p /data /data2 "$MEDIA_DIR/qbittorrent/downloads" "$MEDIA_DIR2"

# --- 8. Attribution des droits ---
echo "🔐 Attribution des droits (PUID=$PUID / PGID=$PGID)..."
chown -R "$PUID:$PGID" /app /data /data2

# --- 9. Copie du docker-compose (+ surcouche Traefik optionnelle) ---
echo "📄 Copie du docker-compose..."
cp "$SOURCES_DIR/docker-compose.yml" "$DEPLOY_DIR/docker-compose.yml"
cp "$SOURCES_DIR/docker-compose.traefik.yml" "$DEPLOY_DIR/docker-compose.traefik.yml"
if [[ "$(get_env COMPOSE_FILE)" == *traefik* ]]; then
  echo "✔ Surcouche Traefik activée (COMPOSE_FILE)"
fi

# --- 10. Vérification du docker-compose ---
echo "🔍 Vérification du fichier docker-compose..."
cd "$DEPLOY_DIR"
docker compose config > /dev/null
echo "✔ docker-compose.yml valide"

# --- 11. Lancement de la stack ---
# docker compose lit automatiquement COMPOSE_PROFILES dans le .env
echo "🚀 Lancement du Hub Multimédia..."
docker compose up -d
echo "✔ Stack lancée"

# --- 12. Vérification des containers ---
echo "🔍 État des containers :"
docker compose ps

echo ""
echo "-------------------------------------------"
echo "🎉 Déploiement terminé !"
echo "-------------------------------------------"
echo "📌 Accès aux services :"
has_profile plex     && echo " - Plex          : http://$SERVER_IP:32400/web"
has_profile jellyfin && echo " - Jellyfin      : http://$SERVER_IP:8096"
echo " - Sonarr        : http://$SERVER_IP:8989"
echo " - Radarr        : http://$SERVER_IP:7878"
echo " - Lidarr        : http://$SERVER_IP:8686"
echo " - Bazarr        : http://$SERVER_IP:6767"
echo " - Seerr         : http://$SERVER_IP:5055"
echo " - Prowlarr      : http://$SERVER_IP:9696"
echo " - qBittorrent   : http://$SERVER_IP:8080"
echo " - FlareSolverr  : http://$SERVER_IP:8191"
has_profile plex      && echo " - Tautulli      : http://$SERVER_IP:8181"
echo " - Cleanuparr    : http://$SERVER_IP:11011"
has_profile portainer && echo " - Portainer     : http://$SERVER_IP:9000"
has_profile renamarr  && echo " - Renamarr      : http://$SERVER_IP:$(get_env RENAMARR_PORT | grep . || echo 8090)"
echo "-------------------------------------------"
