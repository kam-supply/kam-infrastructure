# kam-infrastructure

Environnements, versions épinglées et procédures de la plateforme KAM (ERPNext / Frappe), avec un environnement de développement local sous Docker.

> Phase laboratoire : aucun secret réel, aucune donnée d'usine, aucune base ERP réelle.

## Contenu

| Élément | Rôle |
|---|---|
| `compose.dev.yml` | Environnement ERPNext de développement (projet Docker `erpnext-dev`, http://localhost:8081) |
| `pwd.yml` | Instance de démonstration (http://localhost:8080), mots de passe fictifs |
| `dev.ps1` | Commandes du quotidien : `start`, `stop`, `status`, `logs`, `shell`, `build`, `migrate`, `restart`, `watch` |
| `development/setup.sh` | Initialisation du site dans le conteneur |
| `development/approved-apps.txt` | Liste d'autorisation des applications optionnelles |
| `.env.example` | Variables fictives à copier vers `.env` (non versionné) |
| `versions.lock.json` | Versions épinglées : source de vérité |
| `scripts/fetch-apps.ps1` | Télécharge `frappe`, `erpnext` et `nexus_theme` aux versions verrouillées |
| `scripts/check-versions.ps1` | Vérifie que `compose.dev.yml` et `pwd.yml` suivent `versions.lock.json` |
| `erpnext-dev.code-workspace` | Espace de travail VS Code |
| `docs/` | Installation, intégration de `nexus_theme`, procédures et résultats de tests |

## Démarrage rapide (Windows, PowerShell)

Prérequis : Docker Desktop démarré (conteneurs Linux), Git pour Windows, PowerShell. Il n'est pas nécessaire d'installer Python, Node ou MariaDB sur Windows.

```powershell
git clone https://github.com/kam-supply/kam-infrastructure.git
Set-Location kam-infrastructure
Copy-Item .env.example .env       # valeurs fictives de développement
./scripts/fetch-apps.ps1          # télécharge frappe, erpnext, nexus_theme aux versions de versions.lock.json
./scripts/check-versions.ps1      # vérifie la cohérence des versions
./dev.ps1 start
```

Si la stratégie PowerShell bloque les scripts :

```powershell
powershell -ExecutionPolicy Bypass -File ./dev.ps1 start
```

- Développement : <http://localhost:8081>
- Identifiant : `Administrator`
- Mot de passe initial : valeur de `ADMIN_PASSWORD` dans `.env` (`admin` par défaut, voir `.env.example`)
- Site interne : `development.localhost`
- WebSocket : port local 9001

Le premier démarrage crée le site et compile les ressources : il est long. Les démarrages suivants réutilisent les volumes existants.

Il s'agit d'une **nouvelle base de test**, avec l'assistant de configuration ERPNext à compléter au premier accès. Les données de l'instance définie par `pwd.yml` (port 8080) ne sont pas copiées. Le projet Docker de développement s'appelle `erpnext-dev` et possède ses propres volumes. Les ports de développement et de démonstration sont liés à `127.0.0.1` : ils ne sont accessibles que depuis ce PC.

## Code source des applications

`development/apps/` contient les clones locaux, créés par `scripts/fetch-apps.ps1` :

- ERPNext : `development/apps/erpnext/erpnext`, version 16.54.0.
- Frappe : `development/apps/frappe/frappe`, version 16.55.2.
- `nexus_theme` : application tierce, branche `version-16`, commit épinglé.

ERPNext et Frappe sont clonés aux versions de l'image `frappe/erpnext:v16.54.0`, sur une branche locale `local-development`. Le clonage est limité à la version choisie : il ne contient pas tout l'historique Git.

Ces dossiers ne sont **jamais versionnés** dans ce dépôt. Le cœur d'ERPNext et de Frappe n'est pas modifié : pour des extensions métier durables, utiliser une application Frappe personnalisée (`kam_lab`, dépôt `kam-erp`), ce qui facilite les mises à jour.

Les sources sont montées directement dans Docker. Les dépendances Python sont celles de l'image. Les dépendances Node et les fichiers compilés restent dans des volumes Linux pour préserver leurs liens et permissions.

## Appliquer les modifications

- Python : enregistrer les fichiers, puis lancer `./dev.ps1 restart` et actualiser le navigateur. Le rechargement automatique est désactivé, car il n'a pas détecté les changements lors du test avec le partage Windows/Docker. Cette commande redémarre aussi les workers et le service temps réel.
- JavaScript/CSS compilés : `./dev.ps1 build`, puis actualiser le navigateur.
- Compilation en continu facultative : `./dev.ps1 watch`. Si les événements de fichiers Windows ne sont pas détectés, utiliser `./dev.ps1 build`.
- Schéma, DocTypes, patches : `./dev.ps1 migrate`.

Le mode développeur est activé. Ne pas utiliser `bench update` pour changer les versions indépendamment de l'image.

### Ajouter une application

Placer l'application dans `development/apps/<nom>` (avec un `pyproject.toml`), puis ajouter son nom à `development/approved-apps.txt`. Au démarrage, `development/setup.sh` ne retient que ces applications autorisées qui sont effectivement présentes. Le chemin Python de chaque application autorisée est ajouté automatiquement; il n'est pas nécessaire de modifier `compose.dev.yml`. Relancer `./dev.ps1 start`, puis installer l'application sur le site et migrer. Exemple détaillé : `docs/integration-nexus-theme.md`.

## Commandes utiles

```powershell
./dev.ps1 status
./dev.ps1 logs
./dev.ps1 shell
./dev.ps1 stop
git -C development/apps/erpnext status --short
git -C development/apps/frappe status --short
```

`stop` conserve les données. Éviter `docker compose down -v`, qui supprimerait les volumes de la configuration ciblée.

## Règles essentielles

- `development/apps/` n'est **jamais versionné** : Frappe, ERPNext et `nexus_theme` sont téléchargés aux versions de `versions.lock.json`.
- Une montée de version modifie `versions.lock.json`, `compose.dev.yml` et `pwd.yml` dans la **même PR**.
- `main` ne reçoit que des PR approuvées, fusionnées par l'admin en Squash and merge.
- Ne jamais committer `.env`, `site_config.json`, des sauvegardes, des jetons ou des données réelles.

Voir `CONTRIBUTING.md` pour le workflow complet.

Configuration : `compose.dev.yml`. Initialisation : `development/setup.sh`. Documentation officielle de référence : <https://github.com/frappe/frappe_docker/blob/main/docs/05-development/04-alternate-setup.md>...