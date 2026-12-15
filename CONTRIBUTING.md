# Contribuer à kam-infrastructure

## Principe

Une branche courte par tâche, une PR petite et cohérente, une approbation indépendante, fusion par l'admin. Pas de branche permanente par développeur.

## Branches

| Préfixe | Usage | Exemple |
|---|---|---|
| `feature/` | Nouvelle fonctionnalité | `feature/12-demo-item` |
| `fix/` | Correction | `fix/18-setup-apps-list` |
| `docs/` `chore/` | Documentation, maintenance | `chore/13-bump-nexus-theme` |
| `hotfix/` | Urgence (PR et contrôle obligatoires) | `hotfix/42-api-error` |

Le numéro est celui de l'Issue de **ce** dépôt.

## Cycle d'une tâche

```powershell
git switch main
git pull --ff-only origin main
git switch -c feature/12-demo-item
# modifier, puis vérifier
./scripts/check-versions.ps1
git status
git add <fichier>
git commit -m 'feat: add demo item (#12)'
git push -u origin feature/12-demo-item
```

1. Ouvrir une Pull Request (base `main`) avec le modèle fourni et `Closes #12`.
2. Demander la revue d'une personne autre que l'auteur. Corriger sur la même branche si des changements sont demandés.
3. L'admin fusionne en **Squash and merge** quand le check `infra-checks` est vert et la PR approuvée.
4. Synchroniser : `git switch main`, `git pull --ff-only origin main`, `git fetch --prune`, puis `git branch -D <branche>` (le squash empêche `-d`).

## Commits

Préfixes : `feat`, `fix`, `docs`, `test`, `refactor`, `chore`. Message concret en anglais, jamais `update`.

## Interdits

- Approuver sa propre PR.
- `git push --force`, `git reset --hard` sur l'historique partagé.
- Committer `.env`, `site_config.json`, sauvegardes, jetons, données réelles. Si un secret est exposé : le révoquer et le renouveler immédiatement ; supprimer le fichier ne suffit pas.
- Committer le contenu de `development/apps/`.

## Vérifier le bon dépôt avant de pousser

Chaque dossier de `development/apps/` a son propre `.git`.

```powershell
git rev-parse --show-toplevel
git remote -v
git branch --show-current
```

Si `git remote -v` affiche `github.com/frappe/...` ou un autre dépôt amont, ne rien pousser.

## Changer une version

Une seule PR modifie ensemble `versions.lock.json` (`ref` et `commit` des apps, image), `compose.dev.yml` et `pwd.yml`. Elle est testée avec `./scripts/fetch-apps.ps1`, `./scripts/check-versions.ps1` et `./dev.ps1 start` avant la revue.