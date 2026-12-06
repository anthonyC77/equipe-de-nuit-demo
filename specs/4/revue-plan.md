VERDICT: APPROUVE

## Points bloquants (si A_REVOIR/REJETE)
- Aucun.

Vérifications faites :
- Couverture : les 4 critères de la spec sont couverts.
  - Libellés 0, 1 et N : tâche 1.
  - Mise à jour sans rechargement : tâche 2, avec `http.verify()` qui prouve l'absence de second GET.
  - `computed()` sur le signal existant : tâche 1.
  - Tests Vitest couvrant 0, 1, plusieurs et « Terminer » : tâches 1 et 2.
- Faisabilité : tous les fichiers cités existent (`liste-taches.ts`, `liste-taches.spec.ts`, `tache.service.ts` avec `API_TACHES`).
  - `ajouter` et `terminer` passent bien par `taches.update`, donc un `computed` sur `taches` suffit.
  - Les tests existants utilisent `querySelectorAll('li')`. Le plan prévoit un `<p>` pour le compteur, ce qui évite de les casser.
- Périmètre : frontend uniquement. Cela respecte la consigne de l'humain, qui l'emporte sur les commandes backend de CLAUDE.md pour cette nuit. La section 5 du plan ne liste donc à raison que les commandes frontend.

## Suggestions non bloquantes
- TDD de la tâche 2 : le code de production existe déjà après la tâche 1, donc ces deux tests ne seront pas rouges d'eux-mêmes.
  - Ils échoueraient avant la tâche 1, faute de `.compteur`.
  - Pour une vraie preuve de rouge, remplacer temporairement le `computed` par une valeur figée (par exemple `signal(...)` initialisé une fois) et constater l'échec. Commenter le `computed` donne un échec d'une autre nature (le sélecteur est introuvable).
  - Autre option : fusionner les deux tâches en un seul lot de tests écrits avant le code.
- Comparer le texte avec `textContent?.trim()` et `toBe(...)`, pour ne pas dépendre des espaces du template.
- Simplicité : trancher dès maintenant entre un ou deux `computed`, au lieu d'écrire « sinon une seule expression ».
  - Recommandation : un `restantes` (nombre) et un `libelleRestantes`. Le libellé reste ainsi testable et lisible.
  - Ne pas figer `restantes` en `protected` si le template n'en a pas besoin.
- Accessibilité : ajouter `role="status"` (ou `aria-live="polite"`) sur `<p class="compteur">`. Les lecteurs d'écran seront ainsi informés de la mise à jour dynamique. Le coût est nul.
- Test « Ajouter » : pour déclencher la soumission, cliquer sur le bouton « Ajouter » ou envoyer `submit` sur le `<form>`. Renseigner d'abord `input.value`, puis lire `fixture.nativeElement`.
- La spec répète « Pas de changement côté API » dans « Contraintes » et « Hors périmètre ». C'est sans effet sur le plan.
