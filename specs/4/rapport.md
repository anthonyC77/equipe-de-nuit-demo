# Rapport — issue #4 : Afficher le nombre de tâches restantes

Date : 2026-12-06 — mode complet, max-issues = 1. Branche `claude/4-taches-restantes`.

## Ce qui a été fait
- `liste-taches.ts` : sous le `<h1>`, `<p class="compteur" role="status">` affichant « 0 tâche restante », « 1 tâche restante » ou « N tâches restantes ».
  Deux `computed()` sur le signal existant `taches` : `restantes` (tâches non terminées) et `libelleRestantes` (accord du pluriel à partir de 2).
- Aucun changement côté API, service ou modèle.

## Tests ajoutés (Vitest, `liste-taches.spec.ts`)
| Test | Critère |
|---|---|
| 0 tâche → « 0 tâche restante » | pluriel |
| 1 tâche → « 1 tâche restante » | pluriel |
| plusieurs tâches → « N tâches restantes » | pluriel |
| tâches terminées non comptées | définition de « restante » |
| après « Terminer » (PUT), 2 → 1, sans second GET (`http.verify()`) | mise à jour sans rechargement |
| après « Ajouter » (POST), 0 → 1 | mise à jour sans rechargement |

TDD : tâche 1 — 4 tests rouges (`.compteur` introuvable) puis verts. Tâche 2 — rouge obtenu en figeant temporairement `restantes` à `signal(0)`, puis code restauré (aucune trace dans le diff).

## Vérification (frontend uniquement, sur consigne de l'humain)
- `npm ci` ✅ — `npx ng build` ✅ — `npm test -- --watch=false` ✅ 8/8.
- Commandes backend (`dotnet …`) **non exécutées** : backend non touché et SDK .NET absent de la session.

## Points d'attention pour la revue humaine
- Au premier affichage, avant la réponse de l'API, le compteur montre « 0 tâche restante » (et `role="status"` l'annonce). Pas d'état de chargement : hors périmètre.
- Le test « Ajouter » renseigne `input.value` sans événement `input` ; il marche car le composant lit la valeur du DOM, mais deviendrait fragile avec un formulaire lié.
- Pour la tâche 2, l'échec rouge du test « Terminer » portait sur l'assertion initiale, pas sur celle après le clic.

## Coût approximatif
- Plan : 1 tour (APPROUVE du premier coup).
- Code : tâche 1 — 1 tour (OK) ; tâche 2 — 1 tour (OK).
- 6 sous-agents au total.
