# Explication de l'intégration de Nexus Theme au projet local de développement ERPNext v16

> Document historique de la préparation initiale. Le chemin du dossier de travail est noté `<RACINE_DU_DEPOT>`. Les mots de passe de développement sont désormais lus depuis `.env` (voir `README-DEVELOPPEMENT.md`).

Ce document explique étape par étape la méthode utilisée pour intégrer **Nexus Theme** (`v2.1.2`, branche `version-16`) en tant qu'application additionnelle (addon) dans l'environnement local de développement ERPNext relié à Docker (`erpnext-dev`), sans modifier le code source d'ERPNext ni de Frappe et sans altérer la base de données existante.

---

## 1. Analyse de l'environnement existant (Étape A)

Avant toute modification, l'architecture réelle du projet dans `<RACINE_DU_DEPOT>` a été inspectée :

- **Projet Docker de développement** : `erpnext-dev` défini dans `compose.dev.yml` (indépendant de l'instance `pwd.yml` sur le port `8080`).
- **URL et site actif** : `http://localhost:8081` → site interne `development.localhost` (`developer_mode = 1`).
- **Emplacement de `frappe-bench`** : `/home/frappe/frappe-bench` à l'intérieur des conteneurs Docker.
- **Montage des sources** : le dossier local `./development/apps` est monté directement dans `/home/frappe/frappe-bench/apps`.
- **Versions installées** :
  - Frappe : `16.55.2` (Python `3.14.10` dans `/home/frappe/frappe-bench/env`)
  - ERPNext : `16.54.0`
- **État Git initial** : les dépôts `development/apps/frappe` et `development/apps/erpnext` étaient propres sur la branche `local-development`.
- **Exécution des commandes Bench** : les commandes `bench` doivent être exécutées dans le conteneur `erpnext-dev-backend-1` (et non directement sur Windows).

### Point d'architecture important identifié

Dans `compose.dev.yml` :
1. Les services `setup`, `backend`, `worker`, `scheduler` et `websocket` sont des conteneurs séparés basés sur la même image `frappe/erpnext:v16.54.0` et **ne partagent pas le dossier `/home/frappe/frappe-bench/env`**. Une simple commande `bench get-app` exécutée dans `backend` n'aurait enregistré le module Python que dans le conteneur `backend` (éphémère) et aurait laissé `worker` et `scheduler` sans accès à `nexus_theme`.
2. Le script `development/setup.sh` réécrivait `sites/apps.txt` avec uniquement `frappe` et `erpnext` à chaque exécution du service `setup`.

---

## 2. Vérification de compatibilité et sauvegarde (Étape B)

### Compatibilité vérifiée

Inspection du dépôt officiel `https://github.com/abbas0444/nexus_theme` (branche `version-16`, version `2.1.2`) :
- Dépendance Frappe déclarée : `frappe >=16.0.0,<17.0.0` et `requires-python >=3.14` → **compatible avec Frappe 16.55.2 / Python 3.14.10**.
- **Aucune dépendance Python ou npm externe** ajoutée.
- **Impact limité et documenté** :
  - Création de ses propres DocTypes (`Theme Definition`, `User Theme Preference`, `User Sound Preference`, `Theme Settings`), d'un workspace `Nexus Theme` et de 2 entrées dans `Navbar Settings` (`Theme Studio`, `Sound Settings`).
  - Création d'un rôle dédié `Theme User` attribué aux utilisateurs Desk afin qu'ils puissent enregistrer leurs préférences de thème sans modifier les rôles ERPNext existants.
  - Toutes les options secondaires (thème imposé au site, page de connexion personnalisée, Nexus Home Page, restriction des thèmes) restent **désactivées par défaut**.
  - Présence d'un hook `before_uninstall` propre permettant une désinstallation complète.

### Sauvegarde préalable du site et de la base de données

Avant toute installation, une sauvegarde complète (base de données, fichiers publics/privés et configuration du site) a été effectuée :

```powershell
docker exec erpnext-dev-backend-1 bash -c "bench --site development.localhost backup --with-files"
```

Fichiers créés dans `/home/frappe/frappe-bench/sites/development.localhost/private/backups/` :
- `20261123_123106-development_localhost-database.sql.gz`
- `20261123_123106-development_localhost-files.tar`
- `20261123_123106-development_localhost-private-files.tar`
- `20261123_123106-development_localhost-site_config_backup.json`

---

## 3. Ajout de Nexus Theme et persistance Docker (Étape C)

### 3.1. Clonage de l'application (branche `version-16`)

L'application a été clonée directement dans `./development/apps/nexus_theme` (au même niveau que `frappe` et `erpnext`) :

```powershell
git clone --branch version-16 --single-branch https://github.com/abbas0444/nexus_theme.git "<RACINE_DU_DEPOT>\development\apps\nexus_theme"
```

### 3.2. Modifications strictement minimales pour la persistance Docker

Seuls **2 fichiers de configuration** ont été ajustés pour garantir que `nexus_theme` fonctionne sur tous les conteneurs et persiste après redémarrage ou recréation :

1. **`compose.dev.yml`** (bloc `x-app.environment`) : ajout de `PYTHONPATH` afin que `setup`, `backend`, `worker`, `scheduler` et `watch` puissent importer `nexus_theme` sans reconstruire l'image Docker :
   ```yaml
   PYTHONPATH: /home/frappe/frappe-bench/apps/nexus_theme
   ```
2. **`development/setup.sh`** (génération de `sites/apps.txt`) : ajout conditionnel de `nexus_theme` si le dossier `apps/nexus_theme` est présent, afin d'éviter son effacement lors d'un `.\dev.ps1 start` :
   ```bash
   {
     printf 'frappe\nerpnext\n'
     if [ -d apps/nexus_theme ]; then
       printf 'nexus_theme\n'
     fi
   } > sites/apps.txt
   ```

Application de ces réglages (sans toucher aux conteneurs `db`, `redis-cache`, `redis-queue`) :

```powershell
powershell -ExecutionPolicy Bypass -File .\dev.ps1 start
```

### 3.3. Installation sur le site, migration et compilation des assets

Commandes exécutées dans le conteneur `erpnext-dev-backend-1` :

```bash
bench --site development.localhost install-app nexus_theme
bench --site development.localhost migrate
bench build --app nexus_theme
bench --site development.localhost clear-cache
```

Puis redémarrage des services applicatifs :

```powershell
powershell -ExecutionPolicy Bypass -File .\dev.ps1 restart
```

Résultat :
- `nexus_theme 2.1.2` est installé aux côtés de `frappe 16.55.2` et `erpnext 16.54.0`.
- Les 27 bundles CSS/JS de `nexus_theme` ont été compilés et ajoutés dans `sites/assets/assets.json` tout en conservant les bundles existants de Frappe et d'ERPNext.
- Les 17 thèmes prédéfinis ont été chargés dans `Theme Definition`.

---

## 4. Activation du thème pour l'utilisateur de développement (Étape D)

- **Thème activé** : **Ocean Breeze** (`ocean-breeze`), thème moderne clair avec barre latérale `Gradient`.
- **Portée** : appliqué **uniquement à l'utilisateur `Administrator`** via l'API officielle `nexus_theme.api.set_active_theme` (enregistrement dans `User Theme Preference` pour `Administrator`, `source = user`).
- **Paramètres globaux préservés** dans `Theme Settings` :
  - `site_default_theme = NULL` (aucun thème forcé sur les autres utilisateurs)
  - `use_nexus_login = 0` (page de connexion Frappe conservée)
  - `apply_to_website = 0` (site web inchangé)
  - `use_nexus_home = 0` (page d'accueil ERPNext inchangée)
  - `restrict_theme_choice = 0` (aucune restriction de choix)

---

## 5. Vérifications effectuées (Étape E)

Les contrôles suivants ont tous été validés après installation et après redémarrage (`.\dev.ps1 restart`) :

- **Import Python multi-conteneurs** : `nexus_theme` (`2.1.2`) importé avec succès dans `backend`, `worker` et `scheduler`.
- **Services Docker** : tous les conteneurs (`db`, `redis-cache`, `redis-queue`, `backend`, `websocket`, `worker`, `scheduler`) actifs et sains.
- **Assets CSS/JS** : tous les **105 fichiers CSS/JS** chargés par `/app` (57 Frappe, 11 ERPNext, 37 Nexus Theme) répondent en **HTTP 200** (aucun 404/500).
- **Modules et données existantes** : la société existante (`Kam supply`), les utilisateurs (`Administrator`, `Guest`) et les endpoints ERPNext (`/app`, `Company`, `DocType`, `Item`, `Customer`, `/app/nexus-theme`, `/app/theme-studio`) fonctionnent normalement en HTTP 200.
- **Intégrité du code source** : `git status` reste totalement propre dans `development/apps/frappe` et `development/apps/erpnext`.
- **Persistance après redémarrage** : après `.\dev.ps1 restart`, `nexus_theme 2.1.2` et la préférence `ocean-breeze` de `Administrator` restent actifs.
- **Test de retour au thème original** : l'appel à `nexus_theme.api.clear_active_theme` a bien rendu la main au thème Frappe natif (`theme: None`, `source: frappe`), puis `ocean-breeze` a été réappliqué.

---

## 6. Utiliser et changer de thème dans ERPNext

Depuis `http://localhost:8081` :
- **Theme Studio** : menu utilisateur / paramètres de la barre latérale → **Theme Studio** (ou directement `http://localhost:8081/app/theme-studio` ou `http://localhost:8081/app/nexus-theme`).
- **Palette de commandes** : appuyer sur `Ctrl+K` puis taper `Open Theme Studio` ou `Switch theme` pour sélectionner l'un des 17 thèmes prédéfinis (`Ocean Breeze`, `Midnight Indigo`, `Material Ocean`, `Nord Frost`, `Tokyo Night`, `Graphite Dark`, `GitHub Light`, `GitHub Dark`, `Dracula`, `Forest Green`, `Mint Fresh`, etc.).
- **Sélecteur natif** : le bouton **Toggle Theme** de la barre latérale propose également les thèmes Nexus Theme.

---

## 7. Revenir au design ERPNext original

### Retour instantané pour votre utilisateur (sans désinstaller l'application)

- Appuyer sur `Ctrl+K` puis choisir **Use Frappe's own theme**, **ou**
- Ouvrir **Toggle Theme** dans la barre latérale et sélectionner le thème Frappe natif (**Light** ou **Dark**), **ou**
- Via PowerShell :
  ```powershell
  docker exec erpnext-dev-backend-1 bench --site development.localhost execute nexus_theme.api.clear_active_theme
  ```

### Désinstallation complète de l'application (optionnelle)

Le hook `before_uninstall` de Nexus Theme supprime automatiquement le rôle `Theme User`, ses entrées de menu, son icône et ses DocTypes :

```powershell
docker exec erpnext-dev-backend-1 bench --site development.localhost uninstall-app nexus_theme --yes
powershell -ExecutionPolicy Bypass -File .\dev.ps1 restart
```

Si vous souhaitez aussi retirer complètement les fichiers :
1. Supprimer le dossier `development/apps/nexus_theme`.
2. Retirer la ligne `PYTHONPATH: /home/frappe/frappe-bench/apps/nexus_theme` de `compose.dev.yml`.
3. Relancer `powershell -ExecutionPolicy Bypass -File .\dev.ps1 start` (`setup.sh` mettra automatiquement à jour `sites/apps.txt` sans `nexus_theme`).
