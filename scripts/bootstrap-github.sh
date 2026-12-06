#!/usr/bin/env bash
# Crée le dépôt GitHub du POC « équipe de nuit » : dépôt, push, labels, protection de main,
# issue « Journal de nuit » épinglée et 3 issues de démonstration.
#
# Prérequis : git, GitHub CLI (`gh auth login` déjà fait).
# Usage (depuis la racine du dépôt) :
#   ./scripts/bootstrap-github.sh                 # dépôt public « equipe-de-nuit-demo »
#   NOM=mon-poc VISIBILITE=private ./scripts/bootstrap-github.sh
#
# Pourquoi public par défaut : sur un compte GitHub Free, la protection de branche (ruleset)
# n'est pas disponible pour les dépôts privés, et les minutes Actions sont illimitées en public.
# Le code de démo ne contient aucun secret.
set -euo pipefail

NOM="${NOM:-equipe-de-nuit-demo}"
VISIBILITE="${VISIBILITE:-public}"

command -v gh >/dev/null || { echo "Installe GitHub CLI : https://cli.github.com"; exit 1; }
gh auth status >/dev/null || { echo "Lance d'abord : gh auth login"; exit 1; }
PROPRIO="$(gh api user --jq .login)"
DEPOT="$PROPRIO/$NOM"

echo "==> 1. Dépôt $DEPOT ($VISIBILITE)"
if [[ ! -d .git ]]; then
  git init -q -b main
  git add -A
  git commit -qm "Initialisation du POC équipe de nuit (app démo .NET + Angular, agents)"
fi
gh repo create "$DEPOT" "--$VISIBILITE" --source=. --remote=origin --push \
  --description "POC : agents autonomes de nuit (spec-driven + XP) sur une app .NET/Angular"

echo "==> 2. Labels"
creer_label() { gh label create "$1" --repo "$DEPOT" --color "$2" --description "$3" --force >/dev/null; }
creer_label spec              "c5def5" "Spec rédigée, pas encore planifiée"
creer_label nightly           "5319e7" "À traiter par l'équipe de nuit (poser le soir)"
creer_label nightly-done      "0e8a16" "Traité la nuit : PR Draft ouverte"
creer_label nightly-blocked   "d93f0b" "Bloqué la nuit : voir specs/<id>/blocage.md"
creer_label nightly-question  "fbca04" "L'agent a besoin d'une réponse humaine"
creer_label plan-a-valider    "f9d0c4" "Plan prêt, à valider par un humain (mode 2 nuits)"
creer_label plan-approuve     "1d76db" "Plan validé : la nuit suivante peut coder"

echo "==> 3. Protection de main (ruleset sans contournement)"
if gh api -X POST "repos/$DEPOT/rulesets" --input - >/dev/null 2>&1 <<'JSON'
{
  "name": "protege-main",
  "target": "branch",
  "enforcement": "active",
  "bypass_actors": [],
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false
      } }
  ]
}
JSON
then echo "    ruleset créé"
else echo "    ⚠️ ruleset non créé (dépôt privé sur GitHub Free ?). Le faire à la main ou passer le dépôt en public."
fi

echo "==> 4. Issue « Journal de nuit » (épinglée)"
JOURNAL_URL=$(gh issue create --repo "$DEPOT" --title "Journal de nuit" \
  --body "L'équipe de nuit ajoute ici un commentaire après chaque exécution : date, issues traitées, statut, liens vers les PR. Ne pas fermer.")
gh issue pin "$JOURNAL_URL" --repo "$DEPOT" >/dev/null || true

echo "==> 5. Issues de démonstration"
gh issue create --repo "$DEPOT" --label spec --title "[nuit] Refuser une tâche sans titre" --body "$(cat <<'EOF'
### Intention (le pourquoi)
Aujourd'hui `POST /api/taches` accepte un titre vide ou démesuré, ce qui pollue la liste.

### Critères d'acceptation (testables)
- Étant donné un titre vide ou composé d'espaces, quand j'appelle `POST /api/taches`, alors je reçois `400` avec un `ValidationProblem` qui cite le champ `titre`.
- Étant donné un titre de plus de 200 caractères, alors je reçois `400`.
- Étant donné un titre valide entouré d'espaces, alors la tâche est créée avec le titre sans les espaces superflus.
- Les tests d'intégration existants restent verts.

### Contraintes et hors périmètre
Pas de nouvelle dépendance NuGet (pas de FluentValidation). Le frontend n'est pas concerné.

### Niveau de risque
Faible : 1 nuit
EOF
)" >/dev/null

gh issue create --repo "$DEPOT" --label spec --title "[nuit] Ajouter un endpoint de santé /api/health" --body "$(cat <<'EOF'
### Intention (le pourquoi)
Pouvoir vérifier d'un coup d'œil que l'API tourne et dans quelle version.

### Critères d'acceptation (testables)
- `GET /api/health` renvoie `200` avec un JSON `{ "statut": "ok", "version": "<version informative de l'assembly Api>" }`.
- Un test d'intégration xUnit vérifie le code et les deux champs.

### Contraintes et hors périmètre
Pas de package HealthChecks UI. Pas de vérification de dépendances externes (il n'y en a pas).

### Niveau de risque
Faible : 1 nuit
EOF
)" >/dev/null

gh issue create --repo "$DEPOT" --label spec --title "[nuit] Afficher le nombre de tâches restantes" --body "$(cat <<'EOF'
### Intention (le pourquoi)
Dans l'écran « Mes tâches », on veut voir combien il en reste sans compter à la main.

### Critères d'acceptation (testables)
- Sous le titre, afficher « 0 tâche restante », « 1 tâche restante » ou « N tâches restantes » (accord du pluriel).
- Le compteur se met à jour quand on ajoute ou termine une tâche, sans recharger la liste.
- Implémenté avec un `computed()` sur le signal existant.
- Tests Vitest couvrant 0, 1 et plusieurs tâches, et la mise à jour après « Terminer ».

### Contraintes et hors périmètre
Pas de changement côté API.

### Niveau de risque
Faible : 1 nuit
EOF
)" >/dev/null

cat <<EOF

✅ Dépôt prêt : https://github.com/$DEPOT
Prochaines étapes :
  1. Vérifier que le workflow CI est vert (onglet Actions).
  2. Installer l'app GitHub « Claude » sur ce dépôt : https://github.com/apps/claude
  3. Créer la tâche planifiée : voir docs/TACHE-PLANIFIEE.md
  4. Le soir : poser le label « nightly » sur UNE des issues de démo.
EOF
