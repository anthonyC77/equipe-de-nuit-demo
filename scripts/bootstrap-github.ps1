<#
  Crée le dépôt GitHub du POC « équipe de nuit » (version PowerShell du script bash) :
  dépôt + push, labels, protection de main, issue « Journal de nuit » épinglée, 3 issues de démo.

  Prérequis : git et GitHub CLI installés, « gh auth login » déjà fait.
  Usage, depuis la racine du dépôt :
    powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap-github.ps1
    powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap-github.ps1 -Nom mon-poc -Visibilite private

  Public par défaut : sur un compte GitHub Free, la protection de branche n'existe pas pour les dépôts
  privés, et les minutes Actions sont illimitées en public. Le code de démo ne contient aucun secret.
#>
param(
  [string]$Nom = "equipe-de-nuit-demo",
  [ValidateSet("public", "private")][string]$Visibilite = "public"
)

# "Continue" : sous Windows PowerShell 5.1, "Stop" transforme la sortie stderr redirigée de gh/git en erreur fatale.
# Les échecs sont détectés via $LASTEXITCODE (fonction Verifier).
$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Verifier($message) {
  if ($LASTEXITCODE -ne 0) { throw "Échec : $message (code $LASTEXITCODE)" }
}

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw "GitHub CLI introuvable : winget install --id GitHub.cli -e, puis rouvrir le terminal." }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw "Git introuvable : winget install --id Git.Git -e, puis rouvrir le terminal." }
gh auth status *> $null; Verifier "gh n'est pas connecté : lance « gh auth login »"

$proprio = (gh api user --jq .login).Trim(); Verifier "lecture du compte GitHub"
$depot = "$proprio/$Nom"
$tmp = (New-Item -ItemType Directory -Path (Join-Path $env:TEMP ("bootstrap-" + [guid]::NewGuid()))).FullName
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Fichier($nomFichier, $contenu) {
  $chemin = Join-Path $tmp $nomFichier
  [System.IO.File]::WriteAllText($chemin, $contenu, $utf8)
  return $chemin
}

Write-Host "==> 1. Dépôt $depot ($Visibilite)"
if (-not (Test-Path .git)) {
  git init -q -b main; Verifier "git init"
  git add -A; Verifier "git add"
  git commit -qm "Initialisation du POC équipe de nuit (app démo .NET + Angular, agents)"; Verifier "git commit (as-tu configuré user.name / user.email ?)"
}
gh repo create $depot "--$Visibilite" --source=. --remote=origin --push --description "POC : agents autonomes de nuit (spec-driven + XP) sur une app .NET/Angular"
Verifier "création du dépôt"

Write-Host "==> 2. Labels"
$labels = @(
  @("spec",             "c5def5", "Spec rédigée, pas encore planifiée"),
  @("nightly",          "5319e7", "À traiter par l'équipe de nuit (poser le soir)"),
  @("nightly-done",     "0e8a16", "Traité la nuit : PR Draft ouverte"),
  @("nightly-blocked",  "d93f0b", "Bloqué la nuit : voir specs/<id>/blocage.md"),
  @("nightly-question", "fbca04", "L'agent a besoin d'une réponse humaine"),
  @("plan-a-valider",   "f9d0c4", "Plan prêt, à valider par un humain (mode 2 nuits)"),
  @("plan-approuve",    "1d76db", "Plan validé : la nuit suivante peut coder")
)
foreach ($l in $labels) {
  gh label create $l[0] --repo $depot --color $l[1] --description $l[2] --force | Out-Null
  Verifier "label $($l[0])"
}

Write-Host "==> 3. Protection de main (ruleset sans contournement)"
$ruleset = Fichier "ruleset.json" @'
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
'@
gh api -X POST "repos/$depot/rulesets" --input $ruleset *> $null
if ($LASTEXITCODE -eq 0) { Write-Host "    ruleset créé" }
else { Write-Warning "ruleset non créé (dépôt privé sur GitHub Free ?). Le faire à la main ou passer le dépôt en public." }

Write-Host "==> 4. Issue « Journal de nuit » (épinglée)"
$journal = Fichier "journal.md" "L'équipe de nuit ajoute ici un commentaire après chaque exécution : date, issues traitées, statut, liens vers les PR. Ne pas fermer."
$journalUrl = (gh issue create --repo $depot --title "Journal de nuit" --body-file $journal).Trim(); Verifier "issue Journal de nuit"
gh issue pin $journalUrl --repo $depot *> $null

Write-Host "==> 5. Issues de démonstration"
$issue1 = Fichier "issue1.md" @'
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
'@
$issue2 = Fichier "issue2.md" @'
### Intention (le pourquoi)
Pouvoir vérifier d'un coup d'œil que l'API tourne et dans quelle version.

### Critères d'acceptation (testables)
- `GET /api/health` renvoie `200` avec un JSON `{ "statut": "ok", "version": "<version informative de l'assembly Api>" }`.
- Un test d'intégration xUnit vérifie le code et les deux champs.

### Contraintes et hors périmètre
Pas de package HealthChecks UI. Pas de vérification de dépendances externes (il n'y en a pas).

### Niveau de risque
Faible : 1 nuit
'@
$issue3 = Fichier "issue3.md" @'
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
'@
gh issue create --repo $depot --label spec --title "[nuit] Refuser une tâche sans titre" --body-file $issue1 | Out-Null; Verifier "issue 1"
gh issue create --repo $depot --label spec --title "[nuit] Ajouter un endpoint de santé /api/health" --body-file $issue2 | Out-Null; Verifier "issue 2"
gh issue create --repo $depot --label spec --title "[nuit] Afficher le nombre de tâches restantes" --body-file $issue3 | Out-Null; Verifier "issue 3"

Remove-Item $tmp -Recurse -Force

Write-Host ""
Write-Host "✅ Dépôt prêt : https://github.com/$depot" -ForegroundColor Green
Write-Host "Prochaines étapes :"
Write-Host "  1. Vérifier que le workflow CI est vert (onglet Actions)."
Write-Host "  2. Installer l'app GitHub « Claude » sur ce dépôt : https://github.com/apps/claude"
Write-Host "  3. Créer la tâche planifiée : voir docs\TACHE-PLANIFIEE.md"
Write-Host "  4. Le soir : poser le label « nightly » sur UNE des issues de démo."
