# 🏷️ Tutoriel de configuration de Renamarr (optionnel)

[Renamarr](https://github.com/fooxytv/Renamarr) renomme les fichiers **déjà présents** dans vos bibliothèques (films et séries) selon un format standard, compatible Plex et Jellyfin. Il s'appuie sur OMDb (films) et TVMaze (séries), et détecte les doublons.

Il complète Sonarr et Radarr : eux gèrent les **nouveaux** téléchargements, Renamarr sert à remettre au propre les fichiers ajoutés à la main ou importés hors des *arr.

> ⚠️ **À lire avant d'utiliser Renamarr**
> - Il **modifie les fichiers directement sur le disque** (renommage et déplacement des doublons).
> - Si un film ou une série est **suivi par Radarr ou Sonarr**, un renommage fait par Renamarr peut leur faire perdre la trace du fichier. Pour ces médias, préférez le renommage intégré de Sonarr/Radarr (*Library → Organize*).
> - Le projet est jeune et peu diffusé : **sauvegardez** vos bibliothèques avant de passer en mode réel.
> - Le hub l'installe donc en **mode aperçu** (`dry_run`) par défaut : aucun fichier n'est modifié tant que vous ne l'avez pas décidé.

---

## 1️⃣ Activer le profil

Dans le `.env`, ajoutez `renamarr` à `COMPOSE_PROFILES` et renseignez une clé OMDb (gratuite, une simple adresse e-mail suffit : https://www.omdbapi.com/apikey.aspx) :

```env
COMPOSE_PROFILES=jellyfin,renamarr
OMDB_API_KEY=votre_cle_omdb
RENAMARR_DRY_RUN=true
RENAMARR_PORT=8090
```

> 💡 Les séries utilisent TVMaze, qui ne demande pas de clé.

---

## 2️⃣ Créer le fichier de configuration

Renamarr lit un **fichier** `/app/renamarr/config.yaml`. Il doit exister **avant** le premier démarrage (sinon Docker crée un dossier à la place) :

```bash
sudo mkdir -p /app/renamarr/data /app/renamarr/duplicates
sudo cp sources/renamarr/config.yaml.example /app/renamarr/config.yaml
```

> ℹ️ Le script autodeploy fait cette étape automatiquement si le profil `renamarr` est actif.

Le modèle est déjà adapté au hub :

| Dans le container | Sur le serveur | Contenu |
|-------------------|----------------|---------|
| `/media/movies` | `/data` | Films |
| `/media/tv` | `/data2` | Séries |
| `/media/duplicates` | `RENAMARR_DUPLICATES_DIR` | Doublons déplacés |

Vous pouvez y ajuster le format de nommage (`naming`) et l'intervalle d'analyse (`scan_interval`, en secondes).

---

## 3️⃣ Démarrer et accéder à l'interface

```bash
docker compose up -d renamarr
```

Ouvrez : http://IP_DE_VOTRE_SERVEUR:8090

> ℹ️ Le port 8090 est utilisé car le 8080 est déjà pris par qBittorrent. Modifiable avec `RENAMARR_PORT`.
> 🔒 Renamarr n'a pas d'authentification : ne l'exposez pas sur Internet. Avec Traefik, il est limité au réseau local.

---

## 4️⃣ Analyser et vérifier les propositions

1. Lancez une analyse (**Scan**)
2. Parcourez les renommages proposés
3. **Approuvez** ou **rejetez** chaque proposition
4. Consultez l'onglet **Duplicates** : les doublons y sont classés par score de qualité

Tant que le mode aperçu est actif, rien n'est modifié sur le disque.

---

## 5️⃣ Passer en mode réel (quand vous êtes prêt)

Une fois les propositions vérifiées et vos bibliothèques sauvegardées :

1. Dans `/app/renamarr/config.yaml` : `dry_run: false`
2. Dans le `.env` : `RENAMARR_DRY_RUN=false`
3. Redémarrez : `docker compose up -d renamarr`
4. Exécutez les renommages approuvés depuis l'interface
5. Lancez ensuite un scan de bibliothèque dans Plex ou Jellyfin

> 💡 Les deux réglages doivent être à `false` : le hub garde les deux à `true` par défaut, par sécurité.

---

## 📚 Pour aller plus loin

Documentation et options avancées (modes d'exécution, format de nommage) :
👉 https://github.com/fooxytv/Renamarr
