# Spec 4 — Afficher le nombre de tâches restantes

> Rédigée par un humain la veille (le « client sur site » d'XP). L'agent ne fait que la recopier depuis l'issue #4.

## Intention (le pourquoi)
Dans l'écran « Mes tâches », on veut voir combien il en reste sans compter à la main.

## Critères d'acceptation (le quoi — testables)
- [ ] Sous le titre, afficher « 0 tâche restante », « 1 tâche restante » ou « N tâches restantes » (accord du pluriel).
- [ ] Le compteur se met à jour quand on ajoute ou termine une tâche, sans recharger la liste.
- [ ] Implémenté avec un `computed()` sur le signal existant.
- [ ] Tests Vitest couvrant 0, 1 et plusieurs tâches, et la mise à jour après « Terminer ».

## Contraintes
Pas de changement côté API.

## Hors périmètre
Pas de changement côté API.

## Niveau de risque
Faible : 1 nuit
