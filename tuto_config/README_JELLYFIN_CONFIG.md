# 🪼 Tutoriel de configuration de Jellyfin (version simplifiée)

Jellyfin est un serveur multimédia **libre et gratuit** permettant de centraliser, organiser et diffuser vos films, séries et musiques sur tous vos appareils. C'est l'alternative open source à Plex : pas de compte en ligne obligatoire, pas d'abonnement.
Ce guide présente uniquement les grandes étapes, sans entrer dans les détails techniques.
Pour toute configuration avancée, veuillez consulter la documentation officielle :
👉 https://jellyfin.org/docs/

> ℹ️ Ce guide concerne l'installation avec `COMPOSE_PROFILES=jellyfin` dans le fichier `.env`.

---

## 1️⃣ Accéder à Jellyfin

Une fois Jellyfin installé, ouvrez l'interface via : http://IP_DE_VOTRE_SERVEUR:8096

Lors de la première ouverture, l'assistant de configuration démarre automatiquement.

> ⚠️ Si la page ne s'affiche pas, vérifiez les logs : `docker logs jellyfin --tail 50`.
> Une erreur de permissions se corrige avec `sudo chown -R 1000:1000 /app/jellyfin` (remplacez 1000 par vos PUID/PGID).

---

## 2️⃣ Langue et compte administrateur

- Choisissez la langue de l'interface (ex : Français)
- Créez le compte **administrateur** (nom d'utilisateur + mot de passe)

> 💡 Ce compte servira aussi à connecter Seerr à Jellyfin : choisissez un mot de passe solide.

---

## 3️⃣ Ajouter les bibliothèques

C'est l'étape principale. Ajoutez vos bibliothèques en pointant vers les dossiers montés dans le container :

| Type de bibliothèque | Chemin dans le container |
|----------------------|--------------------------|
| Films                | `/media`                 |
| Séries               | `/media2`                |

Pour chaque bibliothèque :

- Cliquez sur **Ajouter une médiathèque**
- Sélectionnez le type de contenu (Films, Séries, Musique, etc.)
- Cliquez sur **+** à côté de *Dossiers* et sélectionnez le chemin correspondant
- Choisissez la langue des métadonnées (ex : Français) et le pays (ex : France)
- Validez

> 💡 Les chemins `/media` et `/media2` correspondent aux volumes `/data` et `/data2` montés dans le docker-compose, en **lecture seule** : Jellyfin ne peut pas modifier ou supprimer vos fichiers.

---

## 4️⃣ Langue des métadonnées et accès distant

L'assistant propose ensuite :

- La langue de préférence pour les métadonnées (ex : Français)
- L'autorisation des **connexions distantes** : laissez coché si vous souhaitez accéder à Jellyfin hors de chez vous (via un reverse proxy comme Traefik, ou une redirection de port)

Terminez l'assistant puis connectez-vous avec le compte administrateur.

---

## 5️⃣ Activer le transcodage matériel (optionnel)

Si votre serveur dispose d'un processeur Intel (Quick Sync) ou d'un GPU AMD :

1. Dans le `docker-compose.yml`, décommentez dans le service `jellyfin` :
   ```yaml
   devices:
     - /dev/dri:/dev/dri
   ```
2. Relancez : `docker compose up -d jellyfin`
3. Dans Jellyfin : **Tableau de bord → Lecture → Transcodage**
4. Choisissez l'accélération matérielle (**Intel QuickSync (QSV)** ou **VAAPI**) puis enregistrez

> 💡 Sans transcodage matériel, privilégiez la **lecture directe** (Direct Play) sur vos appareils : elle ne consomme presque pas de CPU.

---

## 6️⃣ Créer des utilisateurs (optionnel)

Dans : **Tableau de bord → Utilisateurs**

- Cliquez sur **+** pour ajouter un utilisateur
- Choisissez les bibliothèques auxquelles il a accès
- Définissez ses droits (lecture, téléchargement, transcodage, contrôle parental)

> 💡 Si Seerr est configuré avec Jellyfin, les utilisateurs Jellyfin peuvent s'y connecter avec leurs identifiants Jellyfin.

---

## 7️⃣ Finaliser et tester

Une fois les bibliothèques ajoutées :

- Lancez un scan : **Tableau de bord → Médiathèques → Analyser toutes les médiathèques**
- Vérifiez que les films et séries apparaissent avec les bonnes affiches et descriptions
- Testez la lecture sur un appareil (navigateur, TV, mobile avec l'application Jellyfin)

---

## 📚 Pour aller plus loin

Ce guide volontairement simplifié ne couvre pas :

- Les plugins (sous-titres OpenSubtitles, Intro Skipper, etc.)
- Les collections et playlists
- L'accès distant sécurisé via Traefik (voir la documentation Traefik du projet)
- L'optimisation des performances serveur

Pour une configuration complète et toujours à jour :
👉 https://jellyfin.org/docs/
