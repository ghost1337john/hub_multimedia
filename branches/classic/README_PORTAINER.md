# Installer Portainer séparément

Il est recommandé d'installer Portainer **séparément** du hub : il sert à gérer les stacks Docker (y compris ce hub) et ne doit pas s’auto-gérer.

> ℹ️ Le docker-compose du hub contient aussi un service Portainer, **désactivé par défaut** (profil `portainer`). Pour l'activer quand même, ajoute `portainer` à `COMPOSE_PROFILES` dans le `.env` (ex : `COMPOSE_PROFILES=jellyfin,portainer`). Dans ce cas, n'utilise pas ce Portainer pour gérer la stack du hub elle-même.

## Installation rapide de Portainer

```bash
sudo docker volume create portainer_data
sudo docker run -d \
  -p 9000:9000 \
  --name=portainer \
  --restart=always \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v portainer_data:/data \
  portainer/portainer-ce:latest
```

Accédez ensuite à l’interface : http://IP_DE_VOTRE_SERVEUR:9000

Créez le compte administrateur à la première connexion.

> Pour déployer le hub multimédia, utilisez l’interface Stacks de Portainer et collez le contenu de [sources/docker-compose.yml](../../sources/docker-compose.yml). Dans les variables d'environnement de la stack, n'oubliez pas `COMPOSE_PROFILES` (`plex` ou `jellyfin`).
