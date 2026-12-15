# Installation locale d’ERPNext avec Docker — étapes appliquées

> Document historique de la préparation initiale. Le chemin du dossier de travail est noté `<RACINE_DU_DEPOT>`. Les mots de passe de développement sont désormais lus depuis `.env` (voir `README-DEVELOPPEMENT.md`).

Ce document décrit la préparation réalisée dans `<RACINE_DU_DEPOT>` pour disposer du code source ERPNext modifiable sur Windows et l’exécuter dans Docker.

## 1. Situation de départ et résultat

Le dossier contenait initialement le fichier `pwd.yml`. Cette configuration utilisait l’image `frappe/erpnext:v16.54.0`, sans montage d’un dossier de code source Windows.

Une seconde configuration, `compose.dev.yml`, a été créée pour le développement, avec des sources locales et une nouvelle base de test.

| Adresse | Projet Docker Compose | Usage | Code exécuté |
|---|---|---|---|
| http://localhost:8080 | `erpnext-docker` | Instance existante conservée | Code de l’image Docker |
| http://localhost:8081 | `erpnext-dev` | Développement local | Code du dossier `development/apps` |

**Les deux instances fonctionnent dans Docker. Pour voir les modifications du code local, utiliser le port 8081.** Les bases de données et les volumes des deux projets sont séparés. Les données de l’ancienne instance n’ont pas été copiées dans la nouvelle.

## 2. Outils utilisés

- Docker Desktop avec les conteneurs Linux et Docker Compose.
- Git pour Windows pour télécharger les sources.
- PowerShell pour lancer les commandes.
- VS Code pour modifier les fichiers, si souhaité.

Ces outils étaient déjà disponibles. Python, Node.js, MariaDB et Redis n’ont pas été installés directement dans Windows pour cette préparation : ils sont fournis par les images Docker.

Vérifications effectuées :

```powershell
Set-Location '<RACINE_DU_DEPOT>'
git --version
docker version
docker compose version
docker ps -a
docker image ls
docker volume ls
```

## 3. Identification des versions existantes

La version du framework Frappe a été vérifiée dans le conteneur existant, car elle n’est pas nécessairement identique à celle d’ERPNext :

```powershell
docker exec erpnext-docker-backend-1 bench version
```

Versions identifiées et utilisées pour les sources locales :

- ERPNext : **16.54.0**.
- Frappe : **16.55.2**.
- Image d’exécution : **`frappe/erpnext:v16.54.0`**.

Ce choix conserve la correspondance entre le code source et les dépendances Python déjà présentes dans l’image.

## 4. Dépôts GitHub réellement clonés

| Projet | Dépôt GitHub | Version clonée | Commit de départ |
|---|---|---|---|
| ERPNext | https://github.com/frappe/erpnext | `v16.54.0` | `495380b59c8701629f25089bd3807e6ddf7f26c6` |
| Frappe | https://github.com/frappe/frappe | `v16.55.2` | `3d1284c5fdb52207a516a49bbf2fd186cb43b3ab` |

Référence consultée pour le développement Docker :
https://github.com/frappe/frappe_docker/blob/main/docs/05-development/04-alternate-setup.md

Le dépôt `frappe/frappe_docker` a servi de référence documentaire ; il n’a pas été cloné lors de cette préparation. La configuration locale a été créée dans le dossier existant.

## 5. Téléchargement du code sur le PC

Les commandes suivantes ont été utilisées. Elles décrivent le premier téléchargement : **ne pas les relancer dans les dossiers déjà clonés**.

```powershell
Set-Location '<RACINE_DU_DEPOT>'
New-Item -ItemType Directory -Path development\apps -Force

git -c core.autocrlf=false clone --depth 1 --branch v16.54.0 https://github.com/frappe/erpnext.git development/apps/erpnext
git -C development/apps/erpnext switch -c local-development
git -C development/apps/erpnext config core.autocrlf false

git -c core.autocrlf=false clone --depth 1 --branch v16.55.2 https://github.com/frappe/frappe.git development/apps/frappe
git -C development/apps/frappe switch -c local-development
git -C development/apps/frappe config core.autocrlf false
```

`--depth 1` récupère la version choisie sans tout l’historique Git. La branche `local-development` permet de travailler localement. Le réglage `core.autocrlf=false` préserve les fins de ligne attendues sous Linux.

Emplacements obtenus :

```text
<RACINE_DU_DEPOT>\development\apps\erpnext
<RACINE_DU_DEPOT>\development\apps\frappe
```

Le code Python métier ERPNext se trouve notamment dans `development/apps/erpnext/erpnext`. Celui du framework est dans `development/apps/frappe/frappe`.

## 6. Fichiers de configuration créés

| Fichier | Rôle |
|---|---|
| `compose.dev.yml` | Définit les services, les ports et les volumes de développement |
| `development/setup.sh` | Configure Frappe, crée le site et compile les ressources |
| `dev.ps1` | Fournit les commandes PowerShell de gestion |
| `erpnext-dev.code-workspace` | Permet d’ouvrir la configuration et les deux dépôts dans VS Code |
| `README-DEVELOPPEMENT.md` | Guide d’utilisation quotidienne |

Pour reproduire cette préparation dans un autre dossier, il faut aussi y copier ces fichiers de configuration, en conservant leur disposition. Le clonage des deux dépôts seul ne crée pas les services Docker de développement.

### Partage des sources avec Docker

Le montage principal dans `compose.dev.yml` est :

```yaml
volumes:
  - type: bind
    source: ./development/apps
    target: /home/frappe/frappe-bench/apps
    bind:
      create_host_path: false
```

Ainsi, les fichiers enregistrés sur Windows sont accessibles directement aux services dans Docker. Il n’est pas nécessaire de reconstruire une image Docker pour chaque modification du code.

Les dépendances Node et les ressources `dist` utilisent des volumes Linux séparés. Cela préserve les liens symboliques et les permissions des dépendances. Les dépendances de `erpnext/banking/node_modules` ont également été ajoutées : elles sont nécessaires pour compiler l’interface bancaire avec Vite.

### Services mis en place

- `db` : MariaDB 11.8, avec une base de développement indépendante.
- `redis-cache` et `redis-queue` : Redis 6.2 Alpine.
- `dependencies` : initialise les volumes de dépendances depuis l’image.
- `setup` : prépare le site avant le lancement des services applicatifs.
- `backend` : serveur de développement, port Windows 8081 vers le port 8000 du conteneur.
- `websocket` : communication temps réel sur le port local 9001.
- `worker` : exécution des tâches en arrière-plan.
- `scheduler` : service de planification Frappe.
- `watch` : service facultatif de surveillance des ressources frontend.

Les ports de développement sont publiés sur `127.0.0.1`. Le projet Compose s’appelle explicitement `erpnext-dev`.

## 7. Initialisation du site

Le script `development/setup.sh`, exécuté dans Docker, réalise notamment les actions suivantes :

1. Déclare les applications Frappe et ERPNext dans `sites/apps.txt`.
2. Prépare le lien vers les ressources statiques.
3. Configure les adresses MariaDB et Redis ainsi que les ports web et WebSocket.
4. Active le mode développeur.
5. Crée `development.localhost` s’il n’existe pas encore et y installe ERPNext.
6. Définit le site par défaut et son URL locale.
7. Exécute `bench build --force` lors de la première préparation.
8. Vide le cache du site.

Commande de création du site utilisée par le script, **à l’intérieur du conteneur** :

```bash
bench new-site development.localhost \
  --mariadb-user-host-login-scope='%' \
  --db-root-username=root \
  --db-root-password=dev-admin \
  --admin-password=admin \
  --install-app erpnext
```

Le marqueur `sites/.local-development-ready` est créé après une compilation réussie. Les démarrages suivants réutilisent la base et les volumes ; ils ne recréent pas le site.

L’entrypoint de l’image est remplacé pour les services applicatifs : seul le script d’initialisation prépare le lien des ressources, afin d’éviter que plusieurs services le modifient simultanément.

## 8. Validation de la configuration et démarrage

Depuis PowerShell :

```powershell
Set-Location '<RACINE_DU_DEPOT>'
docker compose -p erpnext-dev -f compose.dev.yml config --quiet
.\dev.ps1 start
```

La commande principale appelée par le script est :

```powershell
docker compose -p erpnext-dev -f compose.dev.yml up -d
```

Si PowerShell bloque l’exécution du script, utiliser cette commande pour cette invocation :

```powershell
powershell -ExecutionPolicy Bypass -File .\dev.ps1 start
```

La première préparation peut prendre plusieurs minutes, notamment pour copier les dépendances, installer les tables ERPNext et compiler l’interface.

Accès au site de développement : **http://localhost:8081**.

- Identifiant initial : `Administrator`.
- Mot de passe initial : `admin`.
- Nom interne du site : `development.localhost`.

Une nouvelle base nécessite de compléter l’assistant ERPNext au premier accès. Les identifiants ci-dessus sont ceux définis lors de l’installation initiale ; ils peuvent avoir été changés ensuite.

## 9. Modifier le code local et appliquer les changements

Ouvrir `erpnext-dev.code-workspace` dans VS Code, ou ouvrir directement le dossier d’une application.

### Après une modification Python

```powershell
.\dev.ps1 restart
```

Puis actualiser http://localhost:8081. Cette commande redémarre le backend, les workers, le service temps réel et le scheduler.

Le rechargement automatique a été testé, mais n’a pas détecté la modification sur le partage Windows/Docker. Le serveur utilise donc `--noreload` et un redémarrage explicite.

### Après une modification JavaScript ou CSS compilé

```powershell
.\dev.ps1 build
```

Puis actualiser le navigateur. La compilation continue est facultative :

```powershell
.\dev.ps1 watch
```

Utiliser `build` si la surveillance ne détecte pas les changements ou pour une compilation complète, notamment de l’interface bancaire.

### Après une modification nécessitant une migration

Pour les changements de schéma, de DocTypes ou de patches :

```powershell
.\dev.ps1 migrate
```

### Voir les modifications Git

```powershell
git -C development/apps/erpnext status
git -C development/apps/erpnext diff
git -C development/apps/frappe status
git -C development/apps/frappe diff
```

## 10. Commandes de gestion

Toutes ces commandes sont à exécuter depuis `<RACINE_DU_DEPOT>`.

```powershell
.\dev.ps1 start     # Demarrer le developpement
.\dev.ps1 status    # Afficher les services
.\dev.ps1 logs      # Suivre les journaux ; Ctrl+C pour quitter le suivi
.\dev.ps1 shell     # Ouvrir un shell dans le backend
.\dev.ps1 stop      # Arreter le developpement sans supprimer ses donnees
```

`stop` cible uniquement le projet `erpnext-dev`. Il n’arrête pas l’ancienne instance du port 8080. Ne pas ajouter `-v` à une commande `docker compose down` si l’objectif est de conserver les données : cette option supprime les volumes de la configuration ciblée.

## 11. Vérifications réalisées après installation

Les vérifications suivantes ont réussi lors de la préparation :

- Validation de la syntaxe Docker Compose et du script PowerShell.
- Compilation de Frappe, ERPNext, de l’interface bancaire et des traductions.
- Accès HTTP à la page de connexion et à ses ressources sur le port 8081.
- Connexion avec `Administrator` et accès au bureau ERPNext.
- Réponse du transport Socket.IO sur le port 9001.
- Exécution d’un fichier Python temporaire créé dans le dossier Windows.
- Prise en compte d’une modification de ce fichier après `dev.ps1 restart`.
- Suppression du fichier de test et vérification des dépôts Git propres à la fin de cette préparation.
- Vérification que l’ancienne instance sur le port 8080 répondait toujours.

## 12. État des fichiers au moment de rédiger ce guide

La configuration actuellement présente contient aussi un chemin Python pour `nexus_theme`, et `setup.sh` ajoute ce nom à `apps.txt` si le dossier existe. Ces éléments ne font pas partie du clonage initial ERPNext/Frappe décrit ci-dessus. Cette déclaration seule ne démontre pas qu’une application supplémentaire est installée sur le site.

Ce guide documente la préparation initiale et ses vérifications. Il ne réinstalle rien et ne modifie pas les données ou les personnalisations ajoutées depuis.
