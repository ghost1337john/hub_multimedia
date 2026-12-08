# 🌐 Accès HTTPS par nom de domaine avec Traefik (optionnel)

Par défaut, les services du hub sont accessibles par `http://IP_DU_SERVEUR:PORT`.
Si tu disposes déjà d'un **reverse proxy Traefik**, la surcouche [`sources/docker-compose.traefik.yml`](../../sources/docker-compose.traefik.yml) permet d'y accéder en HTTPS par nom de domaine :

| Service | Adresse | Accès |
|---------|---------|-------|
| Sonarr, Radarr, Lidarr, Bazarr, Cleanuparr | `https://sonarr.mondomaine.fr`, ... | Réseau local uniquement |
| Renamarr *(profil renamarr)* | `https://renamarr.mondomaine.fr` | Réseau local uniquement |
| Tautulli *(profil plex)* | `https://tautulli.mondomaine.fr` | Réseau local uniquement |
| Seerr | `https://seerr.mondomaine.fr` | Internet |
| Jellyfin *(profil jellyfin)* | `https://jellyfin.mondomaine.fr` | Internet |

> ℹ️ **Non routés par Traefik :**
> - **Plex** tourne en `network_mode: host` et possède son propre accès distant (Paramètres → Accès à distance).
> - **qBittorrent, Prowlarr et FlareSolverr** partagent le réseau du VPN (Gluetun) : ils restent accessibles uniquement par `IP:PORT` en local.

Cette surcouche ne modifie pas le docker-compose principal : sans elle, le hub fonctionne exactement comme avant.

---

## 🧩 Prérequis

L'installation de Traefik lui-même n'est pas couverte par ce projet. Il te faut :

- Un **Traefik v3** fonctionnel avec :
  - le provider Docker, avec `exposedByDefault: false`
  - le provider **file** (pour les middlewares ci-dessous)
  - un entrypoint HTTPS (par défaut `websecure`)
  - un certresolver Let's Encrypt (par défaut `letsencrypt`)
- Un **réseau Docker externe** partagé avec Traefik (par défaut `proxy`) :
  ```bash
  docker network create proxy
  ```
- Un **nom de domaine** dont les sous-domaines (`sonarr.`, `seerr.`, ...) pointent vers ton serveur (enregistrement DNS `*` ou un par service)

---

## 🛡️ Middlewares attendus

Les routeurs utilisent des middlewares définis dans la configuration *file* de Traefik. Exemple minimal (`dynamic/middlewares.yml`) :

```yaml
http:
  middlewares:
    # Autorise uniquement les adresses du réseau local
    lan-only:
      ipAllowList:
        sourceRange:
          - "127.0.0.1/32"
          - "192.168.0.0/16"
          - "10.0.0.0/8"
          - "172.16.0.0/12"

    # En-têtes de sécurité HTTP
    secure-headers:
      headers:
        stsSeconds: 31536000
        stsIncludeSubdomains: true
        contentTypeNosniff: true
        browserXssFilter: true
        customFrameOptionsValue: "SAMEORIGIN"
        referrerPolicy: "strict-origin-when-cross-origin"
```

> 💡 Sous **Traefik v2**, remplace `ipAllowList` par `ipWhiteList`.
> 💡 Tu peux utiliser tes propres middlewares (CrowdSec, Authelia...) : il suffit de modifier `TRAEFIK_MW_LAN` et `TRAEFIK_MW_PUBLIC` dans le `.env`.

Jellyfin utilise en plus un middleware `jellyfin-headers`, défini directement dans la surcouche, qui applique une politique de sécurité (CSP) compatible avec son interface web.

---

## 🔑 Variables du fichier `.env`

| Variable | Défaut | Rôle |
|----------|--------|------|
| `DOMAIN` | *(obligatoire)* | Domaine principal (ex : `mondomaine.fr`) |
| `TRAEFIK_NETWORK` | `proxy` | Réseau Docker partagé avec Traefik |
| `TRAEFIK_ENTRYPOINT` | `websecure` | Entrypoint HTTPS de Traefik |
| `TRAEFIK_CERTRESOLVER` | `letsencrypt` | Certresolver pour les certificats |
| `TRAEFIK_MW_LAN` | `lan-only@file,secure-headers@file` | Middlewares des outils d'administration |
| `TRAEFIK_MW_PUBLIC` | `secure-headers@file` | Middlewares de Seerr et Jellyfin |

Exemple avec CrowdSec pour les services exposés sur Internet :

```env
TRAEFIK_MW_PUBLIC=crowdsec@file,secure-headers@file
```

---

## 🚀 Activation

### En ligne de commande

Depuis le dossier `sources/`, deux possibilités :

```bash
# Ponctuellement
docker compose -f docker-compose.yml -f docker-compose.traefik.yml up -d
```

ou une fois pour toutes, en décommentant cette ligne du `.env` :

```env
COMPOSE_FILE=docker-compose.yml:docker-compose.traefik.yml
```

Les commandes habituelles (`docker compose up -d`, `ps`, `logs`...) utiliseront alors automatiquement les deux fichiers.

### Avec Portainer

L'éditeur web de Portainer n'accepte qu'un seul fichier. Utilise plutôt une stack de type **Repository** :

1. **Stacks → Add stack → Repository**
2. URL du dépôt : `https://github.com/ghost1337john/hub_multimedia`, référence : `refs/heads/Project`
3. Compose path : `sources/docker-compose.yml`
4. **Additional paths** : `sources/docker-compose.traefik.yml`
5. Ajoute les variables d'environnement (dont `COMPOSE_PROFILES` et `DOMAIN`)

### Vérification

```bash
docker compose config | grep "traefik.http.routers" | head
docker logs traefik --tail 30
```

Ouvre ensuite `https://sonarr.mondomaine.fr` depuis ton réseau local.

---

## ❓ Dépannage

| Symptôme | Cause probable |
|----------|----------------|
| `required variable DOMAIN is missing a value` | `DOMAIN` est vide dans le `.env` |
| `network proxy declared as external, but could not be found` | Le réseau n'existe pas : `docker network create proxy` |
| Erreur 404 de Traefik | Le service n'est pas démarré (profil inactif ?) ou Traefik ne voit pas le réseau `proxy` |
| Erreur 403 Forbidden | Le middleware `lan-only` bloque ton IP : vérifie `sourceRange` |
| `middleware "xxx@file" does not exist` | Le middleware n'est pas défini dans la configuration *file* de Traefik |
| Erreur 502 Bad Gateway | Le container n'est pas encore *healthy* ou n'écoute pas sur le port attendu |
