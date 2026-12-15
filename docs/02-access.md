# 02 - Accès et permissions

> Procédure à compléter pendant les tests. Masquer toute donnée sensible (captures comprises).

| Champ | Valeur |
|---|---|
| Date | |
| Auteur | |
| Statut | À faire / En cours / Validé / Non imposé |

## Objectif

Documenter les permissions réelles (pas seulement les noms d'équipes) et prouver un accès autorisé, un accès refusé, un ajout et un retrait.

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

## Matrice d'accès constatée

| Équipe / compte | kam-infrastructure | kam-erp | kam-git-lab | Constat |
|---|---|---|---|---|
| team-leaders | Maintain | Maintain | Maintain | |
| erp-developers | Write | Write | Write | |
| Compte non membre | Aucun | Aucun | Aucun | Clone refusé ? |

## Tests T1

| Test | Résultat attendu | Résultat réel |
|---|---|---|
| Compte non membre : `git clone` | Repository not found | |
| Ajout à `erp-developers` | Clonage réussi | |
| Retrait de l'équipe | Clonage refusé | |
