


## 📋 Table des matières

- [💻 Installer Debian (pré-requis)](#installer-debian-pré-requis)
- [🐳 Installer Docker & Docker Compose](#installer-docker--docker-compose)
- [🔧 Matériel & système](#matériel--système)
- [🔐 VPN & réseau](#vpn--réseau)
- [📁 Arborescence recommandée](#arborescence-recommandée)
- [Attribution des droits sur les répertoires](#attribution-des-droits-sur-les-répertoires)
- [📁 Points de montage du NAS par rapport au script](#points-de-montage-du-nas-par-rapport-au-script)
- [🎬 Choisir son serveur multimédia (Plex ou Jellyfin)](#-choisir-son-serveur-multimédia-plex-ou-jellyfin)
- [🔑 Fichier .env](#-fichier-env)
- [1️⃣ Cloner le dépôt principal (branche Project)](#1️⃣-cloner-le-dépôt-principal-branche-project)
- [2️⃣ Configurer le fichier .env comme expliquer précédement](#2️⃣-configurer-le-fichier-env-comme-expliquer-précédement)
- [3️⃣ Lancer l'environnement](#3️⃣-lancer-lenvironnement)
- [4️⃣ Vérifier que tout fonctionne](#4️⃣-vérifier-que-tout-fonctionne)
- [🐳 Installation via Portainer (sans ligne de commande)](#🐳-installation-via-portainer-sans-ligne-de-commande)
- [🌐 Accès aux services](#🌐-accès-aux-services)
- [🌐 Configuration des différents services](#🌐-configuration-des-différents-services)

## 💻 Installer Debian (pré-requis)

> Pour un serveur multimédia, Debian 12 ou 13 (stable) est recommandé.

Vous pouvez installer Debian sur :
- une machine physique (PC, serveur, bare metal)
- **ou** une machine virtuelle (VM) sous Proxmox, VirtualBox, VMware, etc.

Instructions pour installer Debian sur une machine physique:

1. Téléchargez l’ISO officiel sur https://www.debian.org/download
2. Créez une clé USB bootable avec [Rufus](https://rufus.ie) (Windows) ou `dd` (Linux/Mac) :
   ```bash
   sudo dd if=debian-XX.iso of=/dev/sdX bs=4M status=progress
   ```
   (remplacez `/dev/sdX` par votre clé USB)
3. Démarrez sur la clé USB et suivez l’installation graphique ou experte.
4. Choisissez un partitionnement adapté, créez un utilisateur, activez sudo.
5. Installez un environnement minimal (pas d’interface graphique nécessaire).
6. Une fois Debian installé, connectez-vous en SSH ou localement pour suivre la suite du guide.

## 🐳 Installer Docker & Docker Compose

Sous Debian 12/13 :

```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg lsb-release
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/debian \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable docker
sudo systemctl start docker
sudo usermod -aG docker $USER
```


> ⚠️ Après avoir exécuté `sudo usermod -aG docker $USER`, vous devez **vous déconnecter puis vous reconnecter** (ou redémarrer votre session) pour que les droits soient pris en compte.
> Vous pourrez alors utiliser la commande `docker` sans sudo. Si vous ne voulez pas fermer votre session, tapez `newgrp docker` dans le terminal courant pour activer le groupe immédiatement.

Vérifiez l’installation :

```bash
docker --version
docker compose version
```

Vous pouvez maintenant suivre la suite du guide.

Avant d'installer ce hub multimédia, assure-toi de disposer des éléments suivants :

### 🔧 Matériel & système
- Un serveur ou une machine virtuelle capable de faire tourner Docker  
- Linux recommandé (Debian, Ubuntu)
- Accès administrateur (sudo) 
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

- Un NAS qui stocke vos fichiers (Series/Films)
- Les partages du NAS paramétrés en montage automatique via le FSTAB
- Un compte ProtonVPN payant

- **Docker**  
- **Docker Compose** (v2 ou supérieur)
- **Portainer** (optionnel, gestion des containers en WebUI)

> ℹ️ Portainer est **désactivé par défaut** dans le docker-compose (profil `portainer`). Il est recommandé de l'installer séparément pour qu'il ne gère pas sa propre stack : voir [README_PORTAINER.md](README_PORTAINER.md).

### 🔐 VPN & réseau
- Un compte **ProtonVPN** (compatible port forwarding)
- Une clé **WireGuard** valide  

### 📁 Arborescence recommandée
Organise tes dossiers pour stocker les configs des containers sur ton serveur comme ceci :

Pour créer tous les dossiers nécessaires en une seule commande :
```bash
sudo mkdir -p \
  /app/gluetun/config \
  /app/qbittorrent/config \
  /app/prowlarr/config \
  /app/sonarr/config \
  /app/radarr/config \
  /app/lidarr/config \
  /app/cleanuparr/config \
  /app/bazarr/config \
  /app/seerr/config \
  /app/flaresolverr/config

# Si tu choisis Plex :
sudo mkdir -p /app/plex/config /app/tautulli/config

# Si tu choisis Jellyfin :
sudo mkdir -p /app/jellyfin/config /app/jellyfin/cache

sudo mkdir -p /data /data2 /data/downloads/qbittorrent/downloads /data/orphaned
```

/app/
  ├── gluetun/config
  ├── qbittorrent/config
  ├── prowlarr/config
  ├── sonarr/config
  ├── radarr/config
  ├── lidarr/config
  ├── cleanuparr/config
  ├── bazarr/config
  ├── seerr/config
  ├── flaresolverr/config
  ├── plex/config          (si Plex)
  ├── tautulli/config      (si Plex)
  ├── jellyfin/config      (si Jellyfin)
  └── jellyfin/cache       (si Jellyfin)

Pour que les containers Docker aient les bons droits sur vos fichiers, récupérez votre **PUID** (User ID) et **PGID** (Group ID) avec :

```bash
id
```

Notez ces valeurs, elles seront utilisées dans le fichier `.env` à la racine du projet.


## Attribution des droits sur les répertoires
```bash
sudo chown -R 1000:1000 /app
sudo chown -R 1000:1000 /data /data2
```
> Remplace `1000:1000` par tes PUID:PGID si différents.

### 📁 Points de montage du NAS par rapport au script
Organise tes points de montage sur ton serveur comme ceci :

/data/
  ├── films 
  ├── series
  └── qbittorrent/
        └── downloads/

## 🎬 Choisir son serveur multimédia (Plex ou Jellyfin)

Le hub propose deux serveurs multimédias. Tu en choisis **un seul** avec la variable `COMPOSE_PROFILES` du fichier `.env` :

| | 📺 Plex | 🪼 Jellyfin |
|---|---|---|
| Valeur dans le `.env` | `COMPOSE_PROFILES=plex` | `COMPOSE_PROFILES=jellyfin` |
| Services installés | Plex + Tautulli (statistiques) | Jellyfin |
| Licence | Propriétaire, compte Plex obligatoire | Libre et gratuit, sans compte en ligne |
| Transcodage matériel | Plex Pass (payant) | Gratuit |
| Port | 32400 | 8096 |

Profils optionnels : ajoute `portainer` (Portainer) ou `renamarr` ([Renamarr](../../tuto_config/README_RENAMARR_CONFIG.md), renommage des fichiers existants), ex : `COMPOSE_PROFILES=jellyfin,portainer`.

> 💡 Tous les autres services (Sonarr, Radarr, Lidarr, Bazarr, Seerr, Prowlarr, qBittorrent...) fonctionnent de la même manière avec les deux serveurs.

### 🔑 Fichier .env
Le dépôt fournit un modèle : `sources/.env.example`. Copie-le en `sources/.env` puis remplis-le avec les informations de ProtonVPN, récupérables comme suit :

Pour OpenVPN, allez dans la section Compte et copiez votre nom d'utilisateur et votre mot de passe.
REMARQUE : POUR QUE LE TRANSFERT DE PORT FONCTIONNE, VOUS DEVEZ AJOUTER «
+pmp » À LA FIN DE VOTRE NOM D'UTILISATEUR DANS LE FICHIER .env.

Pour WireGuard, allez dans la section Téléchargements et créez une nouvelle configuration WireGuard.
Sélectionnez Router, aucun filtrage, et « NAT‑PMP (Port Forwarding) ». Désélectionnez VPN
Accelerator. Lorsque vous cliquez sur Create, une fenêtre affichera la configuration. Copiez la
PrivateKey.

Exemple de fichier rempli (valeurs fictives) :

```
COMPOSE_PROFILES=jellyfin

PUID=1000
PGID=1000
TZ=Europe/Paris
MEDIA_DIR=/data/downloads
MEDIA_DIR2=/data/orphaned

VPN_SERVICE_PROVIDER=protonvpn
VPN_TYPE=wireguard
SERVER_COUNTRIES=Spain,Portugal

OPENVPN_USER=kokorasta695+pmp
OPENVPN_PASSWORD=rgijo7r8g7r@
WIREGUARD_PRIVATE_KEY=aeztgéerzoi7894949

JELLYFIN_PUBLISHED_URL=
```

> ⚠️ N'ajoute pas de commentaire en fin de ligne (`VPN_TYPE=wireguard #openvpn`) : Portainer le garderait dans la valeur.
> 🔒 Le fichier `.env` est ignoré par git : tes identifiants ne seront jamais envoyés sur GitHub.
### 1️⃣ Cloner le dépôt principal (branche Project)

```bash
git clone https://github.com/ghost1337john/hub_multimedia.git
cd hub_multimedia/sources
cp .env.example .env
```

### 2️⃣ Configurer le fichier .env comme expliquer précédement

```bash
nano .env
```

- Choisis ton serveur multimédia avec `COMPOSE_PROFILES` (`plex` ou `jellyfin`)
- Renseigne tes identifiants VPN
- Vérifie les chemins de volumes
- Ajuste `MEDIA_DIR` et `MEDIA_DIR2` selon ton stockage

### 3️⃣ Lancer l'environnement

Depuis le dossier `sources/` :

```bash
sudo docker compose up -d
```
> `docker compose` lit automatiquement `COMPOSE_PROFILES` dans le `.env` et ne démarre que le serveur multimédia choisi.

### 4️⃣ Vérifier que tout fonctionne

```bash
sudo docker compose ps
```
Les services doivent apparaître en **Up**.

---


## 🐳 Installation via Portainer (sans ligne de commande)
Cette méthode permet d'installer tout le hub multimédia directement depuis Portainer, sans utiliser Docker en ligne de commande.

🧭 1. Accéder à Portainer
Ouvre ton navigateur

Va sur l'adresse de ton Portainer :
http://IP_DE_TON_SERVEUR:9000

Connecte‑toi avec ton compte administrateur

📁 2. Préparer les dossiers nécessaires

Avant de déployer la stack, crée les dossiers des prérequis sur ton serveur.

🧩 3. Créer la stack dans Portainer
Dans le menu de gauche, clique sur Stacks

Clique sur Add Stack

Donne un nom à ta stack, par exemple :
hub_multimedia

Colle le contenu de [sources/docker-compose.yml](../../sources/docker-compose.yml) dans le champ Web editor

🔐 4. Ajouter le fichier .env
Toujours dans la page de création de la stack :

Descends jusqu'à la section Environment variables

Clique sur Add an environment file

Colle le contenu de ton .env (basé sur [sources/.env.example](../../sources/.env.example))

⚠️ Vérifie que la variable `COMPOSE_PROFILES` est bien présente (`plex` ou `jellyfin`) : c'est elle qui choisit le serveur multimédia. Sans elle, ni Plex ni Jellyfin ne seront démarrés.

Sauvegarde

🚀 5. Déployer la stack
Vérifie que ton docker-compose.yml et ton .env sont corrects

Clique sur Deploy the stack

Patiente quelques minutes pendant que Portainer télécharge et configure les conteneurs

🔍 6. Vérifier que tout fonctionne
Une fois la stack déployée :

Retourne dans Stacks

Clique sur hub_multimedia

Vérifie que tous les conteneurs sont en Running

## 🌐 Accès aux services

> 💡 Tu as un reverse proxy **Traefik** ? Tu peux accéder aux services en HTTPS par nom de domaine (`https://sonarr.mondomaine.fr`) : voir [README_TRAEFIK.md](README_TRAEFIK.md).

| Service       | URL locale                  |
|---------------|-----------------------------|
| Plex *(profil plex)*         | http://ipduserveur:32400/web  |
| Jellyfin *(profil jellyfin)* | http://ipduserveur:8096       |
| Sonarr        | http://ipduserveur:8989       |
| Radarr        | http://ipduserveur:7878       |
| Lidarr        | http://ipduserveur:8686       |
| Bazarr        | http://ipduserveur:6767       |
| Seerr         | http://ipduserveur:5055       |
| Prowlarr      | http://ipduserveur:9696       |
| qBittorrent   | http://ipduserveur:8080       |
| FlareSolverr  | http://ipduserveur:8191       |
| Tautulli *(profil plex)*     | http://ipduserveur:8181       |
| Cleanuparr    | http://ipduserveur:11011       |
| Portainer *(profil portainer)* | http://ipduserveur:9000     |
| Renamarr *(profil renamarr)*   | http://ipduserveur:8090     |

> ⚠️ qBittorrent, Prowlarr et FlareSolverr passent par **Gluetun**, donc leurs ports sont exposés via le conteneur VPN.

---
## 🌐 Configuration des différents services 

Je vais générer d'autres fichiers tutoriels pour la configuration depuis les WebUIs.
Suivre cette ordre de configuration :

| Service       |
|---------------|
| Plex **ou** Jellyfin |
| Sonarr        | 
| Radarr        |
| Lidarr        |
| Bazarr        |
| Prowlarr      |
| FlareSolverr  |
| qBittorrent   |
| Seerr         |
| Tautulli (Plex uniquement) |
| Cleanuparr    |
