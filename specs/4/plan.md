# Plan — Issue #4 : afficher le nombre de tâches restantes

## 1. Compréhension
Dans `ListeTaches`, afficher sous le titre `<h1>` le nombre de tâches non terminées (`terminee === false`), avec accord : « 0 tâche restante », « 1 tâche restante », « N tâches restantes ». Le compteur est dérivé du signal `taches` via un `computed()`. Il se met donc à jour tout seul après « Ajouter » ou « Terminer », sans nouvel appel `lister()`. Frontend uniquement, l'API n'est pas touchée.

Ambiguïtés (non bloquantes, décisions retenues) :
- « Restante » = tâche avec `terminee === false`. Les tâches terminées ne comptent pas.
- 0 prend le singulier (« 0 tâche restante »), comme l'écrit la spec. Le pluriel ne commence qu'à 2.
- Avant la réponse de l'API (liste initiale vide), le compteur affiche « 0 tâche restante ». Pas d'état de chargement : YAGNI.
- Le message « Aucune tâche pour l'instant. » reste affiché quand la liste est vide, en plus du compteur.
- Le sélecteur de test sera la classe `.compteur`, car la spec ne fixe pas le balisage. Ce sera un `<p class="compteur">`.

## 2. Impact
- Fichiers touchés : `src/Frontend/src/app/taches/liste-taches.ts` (template + `computed`) et `src/Frontend/src/app/taches/liste-taches.spec.ts` (nouveaux tests).
- Inchangés : `tache.ts`, `tache.service.ts`, tout le backend, `.github/`, `.claude/`, `CLAUDE.md`.
- Risques : très faibles. Pas de migration, pas d'API publique, pas de problème de perf (comptage O(n) mémoïsé par `computed`). Les tests existants cherchent `querySelectorAll('li')` : le compteur ne doit donc pas être un `<li>`, sinon le test « affiche les tâches » casserait (2 attendus).
- OnPush : le signal et le `computed` lus dans le template déclenchent le rafraîchissement, donc rien de plus à faire.

## 3. Tâches

### Tâche 1 — Compteur avec accord du pluriel (0, 1, N)
- Tests à écrire d'abord (dans `liste-taches.spec.ts`, avec un helper local qui crée le composant, flush la liste et stabilise) :
  - `affiche « 0 tâche restante » quand la liste est vide` : flush `[]`, le texte de `.compteur` est `0 tâche restante`.
  - `affiche « 1 tâche restante » avec une seule tâche non terminée` : flush d'une tâche `terminee: false`, le texte est `1 tâche restante`.
  - `affiche « N tâches restantes » avec plusieurs tâches non terminées` : flush de 3 tâches dont 1 terminée, le texte est `2 tâches restantes`.
  - `ne compte pas les tâches terminées` : flush de 2 tâches `terminee: true`, le texte est `0 tâche restante`.
- Fichiers à modifier :
  - `liste-taches.ts` : importer `computed`. Ajouter `protected readonly restantes = computed(() => this.taches().filter((t) => !t.terminee).length)`. Ajouter `<p class="compteur">{{ libelleRestantes() }}</p>` sous le `<h1>`. `libelleRestantes` est un second `computed` qui renvoie `` `${n} tâche${n > 1 ? 's' : ''} restante${n > 1 ? 's' : ''}` ``. Sinon, une seule expression `computed` suffit.
- Critère « fini » : les 4 tests passent, les 2 tests existants restent verts, `ng build` compile (pas de `any`, nouveau contrôle de flux).

### Tâche 2 — Mise à jour dynamique après « Terminer » et « Ajouter »
- Tests à écrire d'abord :
  - `met à jour le compteur après « Terminer » sans recharger la liste` : flush de 2 tâches non terminées (« 2 tâches restantes »). Clic sur le premier bouton « Terminer ». `http.expectOne({ method: 'PUT', url: `${API_TACHES}/1/terminer` })` répond `{ id: 1, titre, terminee: true }`. Après stabilisation et `detectChanges`, le texte est `1 tâche restante`. `http.verify()` (déjà dans `afterEach`) prouve qu'aucun second GET n'a eu lieu.
  - `met à jour le compteur après « Ajouter »` : flush `[]` (« 0 tâche restante »). Saisie d'un titre et soumission du formulaire. `expectOne({ method: 'POST', url: API_TACHES })` répond une tâche non terminée. Le texte est `1 tâche restante`.
- Fichiers à modifier : `liste-taches.spec.ts` uniquement. Le code de production de la tâche 1 doit déjà suffire, car `ajouter` et `terminer` passent par `taches.update`. Si un test échoue, corriger le code de production au minimum.
- Critère « fini » : les 2 tests passent, et chaque test a bien été vu échouer avant d'être validé, ce qui est possible en commentant temporairement le `computed` pendant le TDD.

## 4. Hors périmètre
- Tout changement côté backend ou API (consigne de la nuit et spec).
- État de chargement ou d'erreur HTTP, filtrage de la liste, compteur de tâches terminées.
- Internationalisation et bibliothèque de pluriel (une expression ternaire suffit).
- Refactoring du composant (extraction du template, du CSS, etc.) et modification de `Tache` ou de `TacheService`.

## 5. Plan de vérification
Commandes (frontend uniquement, par consigne de l'humain) :
```bash
cd src/Frontend && npm ci && npx ng build && npm test -- --watch=false
```
Tests manuels suggérés pour l'humain (nécessitent l'API lancée par ailleurs, car le backend n'est pas modifié ici) :
1. Ouvrir « Mes tâches » avec une liste vide : « 0 tâche restante » s'affiche sous le titre.
2. Ajouter une tâche : « 1 tâche restante ». En ajouter une deuxième : « 2 tâches restantes ».
3. Cliquer « Terminer » sur l'une : « 1 tâche restante », sans rechargement de la page.
4. Terminer la dernière : « 0 tâche restante ».
