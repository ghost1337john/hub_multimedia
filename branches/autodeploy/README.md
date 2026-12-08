
# 🚀 Installation automatique du Hub Multimédia via Autoscript

## 📋 Table des matières

- [🧩 Prérequis](#-prérequis)
- [📁 Contenu du dossier auto_deploy](#-contenu-du-dossier-auto_deploy)
- [🛠️ Étapes d'installation](#️-étapes-dinstallation)
- [📋 Ce que fait le script](#-ce-que-fait-le-script)
- [🌐 Accès aux services après installation](#-accès-aux-services-après-installation)
- [💾 Sauvegarde des configurations](#-sauvegarde-des-configurations)
- [⚠️ Notes importantes](#️-notes-importantes)

Ce script permet de déployer l'intégralité du hub multimédia sur un serveur **Debian 13 (Trixie)** en une seule commande.

---

## 🧩 Prérequis

- Un serveur ou une VM sous **Debian 13**
- Un accès **root** ou **sudo**
- Une connexion internet active
- Un compte **ProtonVPN** avec une clé WireGuard valide

Pour WireGuard, allez dans la section Téléchargements et créez une nouvelle configuration WireGuard. Sélectionnez Router, aucun filtrage, et « NAT‑PMP (Port Forwarding) ». Désélectionnez VPN Accelerator. Lorsque vous cliquez sur Create, une fenêtre affichera la configuration. Copiez la PrivateKey.

- Les partages NAS montés dans `/data` et `/data2` (via fstab)
- Config minimale :
  - CPU : 4 cœurs
  - RAM : 8 Go
  - Stockage : 64 Go SSD
- Config recommandée (confortable) :
  - CPU : 6 cœurs
  - RAM : 16 Go
  - Stockage : 128 Go SSD

> 💡 **Note sur le transcodage (Plex ou Jellyfin)** : sans transcodage matériel (GPU), chaque flux transcodé peut consommer 1‑2 cœurs CPU.  
> Avec du **Direct Play** (pas de transcodage), 4 cœurs / 8 Go suffisent.  
> Avec **transcodage** pour 2‑3 utilisateurs simultanés, prévoir 6 cœurs / 16 Go ou un GPU compatible (Intel QuickSync, NVIDIA).

---

## 📁 Contenu du dossier `auto_deploy/`

| Fichier | Description |
|---------|-------------|
| `autoscript_install_hub_on_debian.sh` | Script d'installation et de déploiement complet |
| `save_hub.sh` | Script de sauvegarde des configurations des containers |

---

## 🛠️ Étapes d'installation

### 1. Cloner le dépôt sur le serveur


```bash
sudo git clone https://github.com/ghost1337john/hub_multimedia.git
cd hub_multimedia
```

### 2. Créer le fichier `.env`


Avant de lancer le script, copie le modèle fourni et remplis-le :

```bash
sudo cp sources/.env.example sources/.env
sudo nano sources/.env
```

Variables principales :

```
# Serveur multimédia : plex (Plex + Tautulli) ou jellyfin
# Ajouter ",portainer" pour installer aussi Portainer
COMPOSE_PROFILES=jellyfin

PUID=1000
PGID=1000
TZ=Europe/Paris
MEDIA_DIR=/data/downloads
MEDIA_DIR2=/data/orphaned

VPN_SERVICE_PROVIDER=protonvpn
VPN_TYPE=wireguard
SERVER_COUNTRIES=Switzerland
OPENVPN_USER=ton_user+pmp
OPENVPN_PASSWORD=ton_password
WIREGUARD_PRIVATE_KEY=ta_cle_privee
```

> ⚠️ `SERVER_COUNTRIES` : les pays choisis lors de la configuration WireGuard, **en anglais** (ex : `Switzerland` pour la Suisse).

> 🎬 **Plex ou Jellyfin ?** Si `COMPOSE_PROFILES` ne contient ni `plex` ni `jellyfin`, le script te posera la question et enregistrera ta réponse dans le `.env`. Comparatif : voir [le guide classic](../classic/README.md#-choisir-son-serveur-multimédia-plex-ou-jellyfin).

> 💡 **Comment récupérer PUID et PGID ?** Exécutez la commande `id` dans votre terminal. La valeur après `uid=` correspond au **PUID** et celle après `gid=` au **PGID**.
> ```bash
> id
> # uid=1000(plex) gid=1000(plex) → PUID=1000, PGID=1000
> ```

> ⚠️ Le fichier `.env` est **obligatoire**. Sans lui, le script crée `/opt/hub_multimedia/.env` à partir du modèle et s'arrête pour que tu le remplisses. Il s'arrête aussi s'il reste des valeurs `*Add_...*` non remplacées.
> 🔒 Le fichier `.env` est ignoré par git : tes identifiants ne seront jamais envoyés sur GitHub.

### 3. Lancer le script d'installation


```bash
sudo bash branches/autodeploy/auto_deploy/autoscript_install_hub_on_debian.sh
```

---

## 📋 Ce que fait le script

1. Vérifie les droits root
2. Prépare le `.env` dans `/opt/hub_multimedia` (depuis `sources/.env`, ou conserve celui déjà présent) et vérifie qu'il est rempli
3. Demande le serveur multimédia (Plex ou Jellyfin) s'il n'est pas défini dans `COMPOSE_PROFILES`
4. Met à jour le système (`apt update && upgrade`)
5. Installe Docker et Docker Compose (si absents)
6. Crée les dossiers de configuration (`/app/*/config`) **selon le serveur choisi**
7. Crée les dossiers de données (`/data`, `/data2`, `MEDIA_DIR`, `MEDIA_DIR2`)
8. Attribue les droits au PUID/PGID du `.env`
9. Copie `sources/docker-compose.yml` dans `/opt/hub_multimedia`
10. Vérifie la validité du docker-compose
11. Lance les containers (uniquement ceux du profil choisi pour Plex/Jellyfin/Portainer)
12. Affiche l'état des containers et les URLs d'accès

---

## 🌐 Accès aux services après installation

Le script affiche automatiquement les URLs avec l'IP du serveur :

| Service       | Port  |
|---------------|-------|
| Plex *(profil plex)*         | 32400 |
| Jellyfin *(profil jellyfin)* | 8096  |
| Sonarr        | 8989  |
| Radarr        | 7878  |
| Lidarr        | 8686  |
| Bazarr        | 6767  |
| Seerr         | 5055  |
| Prowlarr      | 9696  |
| qBittorrent   | 8080  |
| FlareSolverr  | 8191  |
| Tautulli *(profil plex)*     | 8181  |
| Cleanuparr    | 11011 |
| Portainer *(profil portainer)* | 9000 |
| Renamarr *(profil renamarr)*   | 8090 |

---

## 💾 Sauvegarde des configurations

> ⚠️ **Disclaimer** : La fonctionnalité de sauvegarde est actuellement en phase de test et sera validée/fiabilisée dans une prochaine version. Utilisez-la avec précaution et vérifiez manuellement vos archives si besoin.

Une fois les services configurés via leurs WebUI, utilise le script de sauvegarde :

```bash
sudo bash branches/autodeploy/auto_deploy/save_hub.sh
```

Ce script :
- Arrête proprement les containers
- Archive les configurations des services installés + le docker-compose et le .env
- Redémarre les containers
- Conserve les **5 dernières sauvegardes** (rotation automatique)

Les archives sont stockées dans `/opt/backups/hub_multimedia/`.

---

## ⚠️ Notes importantes

- Les services qBittorrent, Prowlarr et FlareSolverr passent par le VPN (**Gluetun**). Si le VPN ne démarre pas, ces services seront inaccessibles.
- Plex fonctionne en `network_mode: host` pour la découverte réseau. Jellyfin est sur le réseau Docker du hub (ports 8096/tcp et 7359/udp exposés).
- Pour changer de serveur multimédia après l'installation, voir la [FAQ](../../README_FAQ.md#-jellyfin).
- Les montages NAS (`/data`, `/data2`) doivent être configurés dans le **fstab** avant de lancer le script.
