# Équipe de nuit — POC

Application de démo **« Mes tâches »** (.NET 10 + Angular 22) qui sert de terrain d'essai à une
**équipe d'agents Claude Code qui travaille la nuit**, PC éteint, à partir de specs rédigées la veille.

```
Soir (toi)            Nuit (agents, tâche planifiée cloud)                          Matin (toi)
──────────            ─────────────────────────────────────                          ───────────
issue + label   ──▶   planificateur ─▶ relecteur-plan ─▶ codeur ⇄ relecteur-code ─▶  PR Draft + rapport
« nightly »           (plan.md)        (revue-plan.md)   (TDD)     (revue-code.md)    + Journal de nuit
```

## Démarrage
1. **Pousser sur GitHub** (Git Bash sous Windows, ou terminal macOS/Linux) :
   ```bash
   gh auth login                    # une fois
   ./scripts/bootstrap-github.sh    # crée le dépôt, les labels, la protection de main, 3 issues de démo
   ```
2. **Créer la tâche planifiée** : suivre [`docs/TACHE-PLANIFIEE.md`](docs/TACHE-PLANIFIEE.md).
3. **Premier essai** : label `nightly` sur l'issue « endpoint de santé » → *Run now*.

## Lancer l'application en local
```bash
dotnet run --project src/Backend/Api          # API sur http://localhost:5000
cd src/Frontend && npm ci && npx ng serve     # front sur http://localhost:4200
```

## Vérifications (identiques à celles des agents et de la CI)
```bash
dotnet test src/Backend/App.slnx
cd src/Frontend && npx ng build && npm test -- --watch=false
```

## Où est quoi
| Chemin | Rôle |
|---|---|
| `CLAUDE.md` | Contrat de travail des agents : commandes, règles, conventions |
| `.claude/agents/` | Les 4 rôles (tous en Sonnet pour tenir dans un plan Pro) |
| `.claude/commands/nuit.md` | Orchestrateur : budget, boucles max 2, mode « deux nuits » |
| `.claude/settings.json` | Permissions (autorisé : dotnet/npm/git sur `claude/*` ; interdit : push main, curl) |
| `specs/` | Une spec + plan + revues + rapport par issue traitée |
| `.github/workflows/ci.yml` | Build + tests à chaque push/PR, sans IA |
| `.github/ISSUE_TEMPLATE/` | Formulaire « Tâche de nuit » |
| `NIGHTLY.md` | File d'attente de repli si l'agent ne lit pas les issues |

## Les 3 issues de démo (bugs/manques volontaires)
1. `POST /api/taches` accepte un titre vide → validation (backend).
2. Pas d'endpoint `/api/health` → ajout + test (backend, le plus simple pour commencer).
3. Pas de compteur de tâches restantes → `computed()` + tests Vitest (frontend).
