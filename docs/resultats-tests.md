# Résultats des tests

> Une ligne par test et par rejeu. Joindre le lien de PR ou la capture. Un contrôle indisponible est noté « Non imposé » avec raison et action.

| ID | Test | Date | Testeur | Résultat attendu | Résultat réel | Statut | Preuve | Problème / solution |
|---|---|---|---|---|---|---|---|---|
| T0 | Installation de l'environnement | | | `pong` sur `/api/method/ping` | | | | |
| T1 | Accès autorisé, refusé, retiré | | | Clone refusé hors équipe | | | | |
| T2 | Revue avec refus, correction, fusion | | | 2 PR fusionnées, branches supprimées | | | | |
| T3 | Conflit volontaire résolu | | | Les deux changements présents | | | | |
| T4 | Revert d'un squash merge | | | Retour à l'état attendu | | | | |
| T5 | CI rouge puis verte | | | Fusion bloquée si rouge | | | | |
| T6 | Contrôles de l'admin | | | Auto-approbation impossible | | | | |
| T7 | Montée de version cohérente | | | ERREUR puis « Versions coherentes. » | | | | |
| T8 | Fuite de secret fictive | | | Secret retrouvé dans l'historique | | | | |
| T9 | App `kam_lab` installée | | | `kam_lab` dans la liste des apps du site | | | | |

T6 test en cours
