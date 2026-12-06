# Blocage — issue #3 (GET /api/health)

Date : 2026-12-06 — mode demandé : complet, max-issues = 1.

## Constat
1. **SDK .NET absent** : `dotnet --version` → `command not found` (rien dans `~/.dotnet`, `/usr/share/dotnet`, `/usr/lib/dotnet`, `/opt/dotnet`).
   L'installation via `dotnet-install.sh` a été refusée lors d'une tentative précédente.
   Sans SDK : impossible d'appliquer le TDD (étape 4) ni les commandes de vérification obligatoires de CLAUDE.md.
2. **Pas d'accès en écriture GitHub** : `git push` → HTTP 403 (« Claude doesn't have GitHub access »).
   Impossible de pousser la branche ni d'ouvrir la PR Draft.

## Déjà fait (branche `claude/sleepy-johnson-rx1tzg`, non poussée)
- `spec.md`, `plan.md`, `revue-plan.md` (VERDICT : APPROUVE).

## Pour débloquer
- Installer le SDK .NET 10 dans `~/.dotnet` (script d'environnement ou approbation de `dotnet-install.sh`).
- Reconnecter GitHub / installer l'app Claude GitHub sur le dépôt.
- Relancer `/nuit complet 1` : l'implémentation peut reprendre directement à l'étape 4 (plan approuvé).
