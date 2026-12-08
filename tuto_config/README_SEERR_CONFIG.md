# ⭐ Tutoriel de configuration de Seerr (version simplifiée)

Seerr est une interface permettant aux utilisateurs de faire des demandes de films et séries, et de suivre l'état de leur ajout dans votre bibliothèque.  
Ce guide présente uniquement les grandes étapes, sans entrer dans les détails techniques.  
Pour toute configuration avancée, veuillez consulter la documentation officielle :  
👉 https://docs.seerr.dev/

---

## 1️⃣ Accéder à Seerr

Une fois Seerr installé, ouvrez l'interface via : http://IP_DE_VOTRE_SERVEUR:5055


Lors de la première ouverture, l'assistant de configuration vous demande de choisir votre serveur multimédia (Plex ou Jellyfin) : voir l'étape suivante.

---

## 2️⃣ Connecter Seerr au serveur multimédia

Choisissez le serveur correspondant à votre `COMPOSE_PROFILES` :

### 📺 Avec Plex (`COMPOSE_PROFILES=plex`)

- Cliquez sur **Se connecter avec Plex** et autorisez Seerr avec votre compte Plex
  (ce compte devient l'administrateur de Seerr)
- Sélectionnez votre serveur Plex. S'il n'apparaît pas, renseignez à la main :
  - Adresse : `IP_DE_VOTRE_SERVEUR` (Plex est en mode `host`, n'utilisez pas `localhost`)
  - Port : `32400`
- Synchronisez puis cochez les bibliothèques à utiliser (Films, Séries)

### 🪼 Avec Jellyfin (`COMPOSE_PROFILES=jellyfin`)

- Choisissez **Jellyfin**
- Renseignez :
  - URL : `http://jellyfin:8096` (Seerr et Jellyfin sont sur le même réseau Docker)
  - Le nom d'utilisateur et le mot de passe du compte **administrateur** Jellyfin
  - Une adresse e-mail (pour le compte administrateur de Seerr)
- Synchronisez puis cochez les bibliothèques à utiliser (Films, Séries)

> 💡 Si `http://jellyfin:8096` ne répond pas, utilisez `http://IP_DE_VOTRE_SERVEUR:8096`.

---

## 3️⃣ Associer Seerr à Radarr et Sonarr

Dans :

Settings → Services


Ajoutez vos instances Radarr et Sonarr en renseignant :

- L'adresse du service : `sonarr` / `radarr` (nom du container, même réseau Docker)  
- Le port : `8989` (Sonarr) / `7878` (Radarr)  
- La clé API (Settings → General dans Sonarr/Radarr)  

Les options avancées sont détaillées dans la documentation officielle.

---

## 4️⃣ Configurer l'authentification

Dans :

Settings → Users


Vous pouvez :

- Autoriser la connexion avec les comptes de votre serveur multimédia (Plex ou Jellyfin)  
- Gérer les utilisateurs et leurs permissions  

Les méthodes d'authentification sont expliquées en détail dans la documentation officielle.

---

## 5️⃣ Définir les permissions et rôles

Dans :

Settings → Permissions


Vous pouvez définir :

- Les actions autorisées pour les utilisateurs  
- Les limites de demandes  
- Les rôles personnalisés  

Ces paramètres dépendent de votre organisation et de vos besoins.

---

## 6️⃣ Finaliser et tester

Une fois les éléments configurés :

- Vérifiez la connexion à Radarr et Sonarr via **Test**  
- Enregistrez avec **Save**  
- Faites une demande test pour valider le fonctionnement

---

## 📚 Pour aller plus loin

Ce guide volontairement simplifié ne couvre pas :

- Les notifications  
- Les intégrations avancées  
- Les webhooks  
- Les paramètres de quotas  
- Les personnalisations d'interface  

Pour une configuration complète et toujours à jour :  
👉 https://docs.seerr.dev/
