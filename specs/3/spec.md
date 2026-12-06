# Spec 3 — Ajouter un endpoint de santé /api/health

> Rédigée par un humain la veille (le « client sur site » d'XP). L'agent ne fait que la recopier depuis l'issue #3.

## Intention (le pourquoi)
Pouvoir vérifier d'un coup d'œil que l'API tourne et dans quelle version.

## Critères d'acceptation (le quoi — testables)
- [ ] `GET /api/health` renvoie `200` avec un JSON `{ "statut": "ok", "version": "<version informative de l'assembly Api>" }`.
- [ ] Un test d'intégration xUnit vérifie le code et les deux champs.

## Contraintes
Pas de package HealthChecks UI.

## Hors périmètre
Pas de vérification de dépendances externes (il n'y en a pas).

## Niveau de risque
Faible : 1 nuit
