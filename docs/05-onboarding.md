# 05 - Onboarding d'un développeur

> Procédure à compléter pendant les tests. Masquer toute donnée sensible (captures comprises).

| Champ | Valeur |
|---|---|
| Date | |
| Auteur | |
| Statut | À faire / En cours / Validé / Non imposé |

## Objectif

Permettre à un nouvel arrivant d'installer l'environnement et de livrer une première PR sans assistance.

## Prérequis

- 

## Étapes

1. 
2. 
3. 

## Commandes ou menus utilisés

```powershell

```

## Résultat attendu

## Résultat réel

## Preuve

Capture ou lien de PR :

## Problème rencontré et solution

## Checklist

- [ ] Invitation par un administrateur, compte individuel, 2FA activée
- [ ] Accès à l'équipe adaptée (pas d'Owner ni d'Admin par défaut)
- [ ] `git config` : nom et adresse noreply configurés
- [ ] Clonage de `kam-infrastructure` uniquement
- [ ] `Copy-Item .env.example .env`, puis `./scripts/fetch-apps.ps1`
- [ ] `./scripts/check-versions.ps1` OK, `./dev.ps1 start` OK, `ping` répond `pong`
- [ ] Première PR relue et fusionnée
- [ ] Validation par le Team Leader
