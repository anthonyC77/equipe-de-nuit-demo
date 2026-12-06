TACHE: 1
VERDICT: OK

## Corrections demandées (bloquantes)
Aucune.

## Remarques (non bloquantes)
- Périmètre : le diff touche uniquement `liste-taches.ts` et `liste-taches.spec.ts` (frontend), sans débordement. Aucun changement d'API.
- Vérification : `npm test -- --watch=false` relancé par le navigateur, 6 tests sur 6 passent (2 existants + 4 nouveaux). `dotnet` non exécuté, par consigne (issue purement frontend). `ng build` non relancé, mais la compilation des tests l'a exercé.
- Les tests sont non tautologiques. Ils lisent le texte réel de `.compteur` et vérifient 0, 1, N et l'exclusion des tâches terminées. Le test à 3 tâches dont 1 terminée distingue bien le filtre d'un simple `length`. Je ne peux pas vérifier que chaque test a été vu échouer avant le code (TDD).
- Code : `computed()` sur le signal `taches`, OnPush respecté, `@for`/`@if` inchangés, pas de `any`. Le compteur est un `<p>` et non un `<li>`, donc les tests existants restent valides.
- `role="status"` est une région live. La mise à jour sera annoncée par les lecteurs d'écran, ce qui est cohérent avec le critère de mise à jour dynamique. Le choix est discutable au premier chargement (annonce de « 0 tâche restante » avant la réponse de l'API), mais acceptable.
- Le plan prévoyait `restantes` en `protected`, le code le met en `private`. Aucun impact, car il n'est pas lu par le template.
- Restent à couvrir par la tâche 2 : la mise à jour après « Terminer » et après « Ajouter ». Ce sont des critères de la spec, non encore prouvés par un test.

---

TACHE: 2
VERDICT: OK

## Corrections demandées (bloquantes)
Aucune.

## Remarques (non bloquantes)
- Périmètre : le dernier commit ne touche que `src/Frontend/src/app/taches/liste-taches.spec.ts` (+45/-1), comme prévu par le plan. Aucun code de production modifié, aucun changement d'API.
- Vérification : `npm test -- --watch=false` relancé par le navigateur, 8 tests sur 8 passent (6 de la tâche 1 + 2 nouveaux). `dotnet` et `ng build` non exécutés, par consigne.
- Test « Terminer » : il vérifie « 2 tâches restantes » avant le clic, un `PUT .../1/terminer` précis, puis « 1 tâche restante ». L'`afterEach` avec `http.verify()` prouve l'absence de second GET. Le test n'est pas tautologique, car l'état avant et l'état après sont tous deux affirmés.
- Test « Ajouter » : même structure (0 puis 1, `POST` vérifié). L'`input.value` est affecté sans événement `input`, et le test passe, donc le composant lit bien la valeur du DOM. Ce point est fragile si le composant passe plus tard à un champ de formulaire lié. Ce n'est pas bloquant.
- Le cast `as HTMLButtonElement` / `as HTMLInputElement` est acceptable. Il n'y a pas de `any`. Le helper `compteur()` est lisible, mais il est déclaré au milieu du `describe`. On pourrait le remonter en tête du fichier, sans conséquence.
- Je ne peux pas vérifier que chaque test a été vu échouer avant validation (TDD), car le commit ne contient que les tests. Le plan l'admettait, puisque le code de la tâche 1 suffisait déjà.
- Les critères de la spec sont maintenant tous couverts : pluriel (0, 1, N), mise à jour après Terminer et Ajouter, `computed()`, aucun changement d'API.
