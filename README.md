<img width="1264" height="842" alt="Gemini_Generated_Image_bzivrtbzivrtbziv" src="https://github.com/user-attachments/assets/7271c058-62da-450e-828a-1569d611fc0d" />
---

> ⚠️ **Disclaimer — Responsabilité**
>
> L'auteur de ce projet ne peut être tenu responsable de l'usage qui en est fait.
> Chaque utilisateur est entièrement responsable de s'assurer que son utilisation respecte les lois en vigueur dans son pays, notamment en matière de droit d'auteur.
>
> Ce projet fournit uniquement une infrastructure technique destinée à la gestion de contenus **obtenus légalement**.
> Toute utilisation visant à télécharger, partager ou accéder à des œuvres protégées sans autorisation est **strictement interdite** et se fait aux risques et périls de l'utilisateur.

---

# 🎬 Hub Multimédia Automatisé

> *Un écosystème Docker complet, sécurisé et automatisé pour vos bibliothèques multimédias personnelles.*

![Docker](https://img.shields.io/badge/Docker-ready-2496ED?logo=docker&logoColor=white)
![Docker Compose](https://img.shields.io/badge/Compose-v2+-2496ED?logo=docker&logoColor=white)
![Plex](https://img.shields.io/badge/Plex-Media%20Server-E5A00D?logo=plex&logoColor=white)
![Jellyfin](https://img.shields.io/badge/Jellyfin-Media%20Server-00A4DC?logo=jellyfin&logoColor=white)
![ProtonVPN](https://img.shields.io/badge/VPN-ProtonVPN-6D4AFF?logo=protonvpn&logoColor=white)
![Usage](https://img.shields.io/badge/Usage-Personnel%20uniquement-green)

Ce projet est destiné exclusivement à la gestion de contenus multimédias.
Il ne vise en aucun cas à encourager, faciliter ou contourner des mécanismes de protection liés au droit d'auteur.

---

## 📋 Table des matières

- [🧩 Présentation](#-présentation)
- [⚙️ Services inclus](#-services-inclus)
- [🎬 Plex ou Jellyfin ?](#-plex-ou-jellyfin-)
- [🔗 Flux de fonctionnement detaille](#-flux-de-fonctionnement-detaille)
- [🛠️ Prérequis](#-prérequis)
- [🚀 Installation rapide](#-installation-rapide)
- [📁 Structure du projet](#-structure-du-projet)
- [📝 Note sur la configuration](#-note-sur-la-configuration)
- [❓ FAQ / Dépannage](#-faq--dépannage)
- [🗂️ Historique des versions](#-historique-des-versions)

---

## 🧩 Présentation

Ce hub multimédia propose un **écosystème complet, automatisé et sécurisé**, basé sur Docker (ou Portainer).
Il permet de gérer l'organisation, la récupération, les sous‑titres, les demandes utilisateurs et la sécurité réseau via VPN.
Le serveur multimédia est **au choix : Plex ou Jellyfin**.

**L'objectif :** offrir une infrastructure moderne, sécurisée, propre et centralisée pour vos bibliothèques multimédias personnelles.

---

## ⚙️ Services inclus

| # | Service | Rôle | Port |
|---|---------|------|------|
| 1 | 🔐 **Gluetun** | VPN + Firewall (tunnel ProtonVPN) | — |
| 2 | 🧲 **qBittorrent** | Téléchargement sécurisé via VPN | 8080 |
| 3 | 🧭 **Prowlarr** | Gestionnaire d'indexers centralisé | 9696 |
| 4 | 📺 **Sonarr** | Automatisation des séries TV | 8989 |
| 5 | 🎬 **Radarr** | Automatisation des films | 7878 |
| 6 | 🎵 **Lidarr** | Automatisation de la musique | 8686 |
| 7 | 💬 **Bazarr** | Sous‑titres automatiques | 6767 |
| 8 | ⭐ **Seerr** | Interface de demandes utilisateurs | 5055 |
| 9 | 📺 **Plex** *(profil `plex`)* | Serveur multimédia (streaming) | 32400 |
| 10 | 📊 **Tautulli** *(profil `plex`)* | Surveillance et statistiques Plex | 8181 |
| 11 | 🪼 **Jellyfin** *(profil `jellyfin`)* | Serveur multimédia libre (streaming) | 8096 |
| 12 | 🛡️ **FlareSolverr** | Contournement Cloudflare pour Prowlarr | 8191 |
| 13 | 🐳 **Portainer** *(profil `portainer`, optionnel)* | Gestion des containers en WebUI | 9000 |
| 14 | 🧹 **Cleanuparr** | Nettoyage automatisé des téléchargements | 11011 |
| 15 | 🏷️ **Renamarr** *(profil `renamarr`, optionnel)* | Renommage des fichiers existants (avec validation) | 8090 |

> 🔒 **qBittorrent**, **Prowlarr** et **FlareSolverr** utilisent `network_mode: service:gluetun` — ils partagent l'espace réseau du conteneur VPN.
>
> **Avantages de cette architecture :**
> - **Tout le trafic passe par le VPN** : ces services n'ont aucun accès direct à Internet, tout est routé à travers le tunnel WireGuard/OpenVPN.
> - **Kill switch automatique** : si le VPN tombe, ces services perdent toute connectivité — aucune fuite d'IP possible.
> - **Communication locale simplifiée** : les services qui partagent le même namespace réseau communiquent entre eux via `localhost` (ex : Prowlarr → FlareSolverr sur `localhost:8191`).
> - **Ports exposés via Gluetun** : comme ces services n'ont pas leur propre pile réseau, leurs ports sont déclarés sur le conteneur Gluetun — c'est le fonctionnement attendu et recommandé.

---

## 🎬 Plex ou Jellyfin ?

Le serveur multimédia se choisit avec **une seule variable** du fichier `.env` :

```env
COMPOSE_PROFILES=plex       # Plex + Tautulli
COMPOSE_PROFILES=jellyfin   # Jellyfin
```

| | 📺 Plex | 🪼 Jellyfin |
|---|---|---|
| Licence | Propriétaire, compte Plex obligatoire | Libre et gratuit, sans compte en ligne |
| Statistiques | Tautulli inclus | Tableau de bord intégré |
| Transcodage matériel | Plex Pass (payant) | Gratuit |
| Demandes via Seerr | ✅ | ✅ |

Tous les autres services fonctionnent de la même façon avec les deux serveurs.

> 🌐 **Accès par nom de domaine** : si tu utilises Traefik, une surcouche optionnelle permet d'accéder aux services en HTTPS (`https://seerr.mondomaine.fr`). Voir [README_TRAEFIK.md](branches/classic/README_TRAEFIK.md). Profils optionnels : `,portainer` (Portainer) et `,renamarr` (Renamarr), ex : `COMPOSE_PROFILES=jellyfin,portainer`.

---

### 🔗 Flux de fonctionnement detaille

1. L'utilisateur fait une demande de film ou de serie dans Seerr, ou une demande de musique via Lidarr.
2. Seerr transmet ensuite la demande a Sonarr (series) et/ou Radarr (films).
3. Sonarr, Radarr et Lidarr interrogent Prowlarr pour rechercher les indexers adaptes.
4. Prowlarr utilise FlareSolverr si necessaire pour interroger certains indexers proteges.
5. Une fois les releases trouvees, Sonarr, Radarr et Lidarr envoient les taches de telechargement a qBittorrent.
6. qBittorrent, Prowlarr et FlareSolverr sont encapsules dans le tunnel VPN gere par Gluetun (`network_mode: service:gluetun`).
7. Lorsque le telechargement est termine, Sonarr, Radarr et Lidarr importent, renomment et deplacent les fichiers vers les bons dossiers medias.
8. Bazarr s'appuie sur Sonarr et Radarr pour identifier les medias et gerer les sous-titres manquants via ses propres indexers.
9. Cleanuparr nettoie ensuite les elements termines dans qBittorrent et supprime les traces de telechargement selon ta configuration.
10. Plex ou Jellyfin scanne les fichiers finaux et met a jour la bibliotheque.
11. Avec Plex, Tautulli genere ensuite des statistiques sur l'utilisation par les utilisateurs.

---
---

## 🛠️ Prérequis

Les prérequis dépendent du dossier choisi (`branches/classic`, `branches/autodeploy`).

Consulte directement la documentation du dossier cible depuis la section [Installation rapide](#-installation-rapide).

---
## 🚀 Installation rapide

Ce dépôt utilise **une seule branche** (`Project`). Le `docker-compose.yml` et le modèle `.env.example` sont communs à toutes les méthodes d'installation, dans le dossier [`sources/`](sources/).


👉 Pour installer le hub, consulte directement le `README.md` du dossier correspondant à ton besoin :

- **Installation Linux manuelle** : [branches/classic/README.md](branches/classic/README.md)
- **Installation Linux automatisée (Debian)** : [branches/autodeploy/README.md](branches/autodeploy/README.md)

## 📁 Structure du projet

```
hub_multimedia/
├── sources/
│   ├── docker-compose.yml      # Compose unique (profils plex / jellyfin / portainer)
│   ├── docker-compose.traefik.yml  # Surcouche optionnelle : accès HTTPS via Traefik
│   ├── renamarr/config.yaml.example # Modèle de config Renamarr (optionnel)
│   └── .env.example            # Modèle à copier en .env
├── branches/
│   ├── classic/                # Installation manuelle ou via Portainer
│   │   ├── README.md
│   │   ├── README_PORTAINER.md
│   │   └── README_TRAEFIK.md
│   └── autodeploy/             # Installation automatisée (Debian)
│       ├── README.md
│       └── auto_deploy/
│           ├── autoscript_install_hub_on_debian.sh
│           ├── save_hub.sh
│           └── README_SAVE_HUB.md
├── tuto_config/                # Tous les guides de configuration
│   ├── README_BAZARR_CONFIG.md
│   ├── README_CLEANUPARR_CONFIG.md
│   ├── README_JELLYFIN_CONFIG.md
│   ├── README_LIDARR_CONFIG.md
│   ├── README_PLEX_CONFIG.md
│   ├── README_PORTAINER_CONFIG.md
│   ├── README_PROWLARR_CONFIG.md
│   ├── README_RADARR_CONFIG.md
│   ├── README_RENAMARR_CONFIG.md
│   ├── README_SEERR_CONFIG.md
│   ├── README_SONARR_CONFIG.md
│   └── README_TAUTULLI_CONFIG.md
├── CHANGELOG.md
├── README.md                   # Ce fichier
├── README_FAQ.md
└── README_SOURCES.md
```


## 📝 Note sur la configuration

Tous les tutoriels de configuration détaillés pour chaque service (Sonarr, Radarr, Prowlarr, qBittorrent, etc.) sont désormais centralisés dans le dossier :

- [tuto_config/](tuto_config/)

Consulte ce dossier à la racine du projet pour trouver les guides adaptés à chaque composant ou besoin spécifique.

---


## ❓ FAQ / Dépannage

- 🇫🇷 FAQ générale et dépannage : [README_FAQ.md](README_FAQ.md)

## 🗂️ Historique des versions

Consulte le fichier [`CHANGELOG.md`](CHANGELOG.md) pour l'historique complet des versions.


