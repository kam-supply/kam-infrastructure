## Contexte

Pourquoi cette modification ? Issue liee : Closes #

## Changements

- 

## Tests effectues

- [ ] `./scripts/check-versions.ps1` OK
- [ ] Environnement lance localement si le changement le concerne (`./dev.ps1 start`)

## Risques

Impact sur les versions, les volumes Docker ou les autres developpeurs :

## Checklist

- [ ] Aucun secret ni donnee reelle (.env, site_config.json, sauvegardes, jetons)
- [ ] Si une version change : versions.lock.json, compose.dev.yml et pwd.yml modifies ensemble
- [ ] Documentation mise a jour
- [ ] PR petite et coherente