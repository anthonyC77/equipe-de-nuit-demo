# Plan — Issue #3 : endpoint de santé GET /api/health

Mode : plan-seulement (SDK dotnet absent de la session de planification). À valider par un humain avant implémentation. Branche à utiliser : `claude/3-health-endpoint`. PR en brouillon.

## 1. Compréhension

Exposer `GET /api/health` qui renvoie `200` et le JSON `{ "statut": "ok", "version": "<version informative de l'assembly Api>" }`. Le but est de vérifier d'un coup d'œil que l'API tourne et quelle version est déployée. Un test d'intégration xUnit vérifie le code HTTP et les deux champs. Aucun package HealthChecks, aucune vérification de dépendances.

Ambiguïtés (non bloquantes, décisions proposées) :
- « Version informative de l'assembly » : on lit `AssemblyInformationalVersionAttribute.InformationalVersion` de l'assembly qui contient `Program`. Le SDK .NET y ajoute souvent un suffixe `+<hash git>` ; on le renvoie tel quel (pas de nettoyage, YAGNI). À signaler à l'humain si le suffixe gêne.
- Si l'attribut est absent (peu probable avec le SDK), on renvoie `"inconnue"` plutôt que de lever une exception.
- Casse JSON : les valeurs par défaut de minimal API (camelCase) donnent exactement `statut` et `version`. Aucun réglage nécessaire.

## 2. Impact

Fichiers :
- Nouveau : `src/Backend/Api/Sante/SanteEndpoints.cs` (endpoints regroupés par fonctionnalité, comme `Taches/TacheEndpoints.cs`).
- Modifié : `src/Backend/Api/Program.cs` (une ligne : `app.MapSanteEndpoints();` après `app.MapTacheEndpoints();`, plus `using Api.Sante;`).
- Nouveau : `tests/Api.Tests/SanteEndpointsTests.cs`.
- Angular : aucun changement.

Risques :
- Migrations : aucune. API publique : ajout seul, rien de cassé. Performance : négligeable.
- `-warnaserror` : attention aux avertissements de nullabilité (l'attribut peut être null, d'où le `??`).
- Le préfixe `Api.` du namespace : le test doit utiliser `using Api.Sante;` seulement s'il référence le type de réponse ; la version recommandée du test lit le JSON via `JsonDocument` et n'a pas besoin du type.
- Le test compare à la version lue par réflexion sur `typeof(Program).Assembly` (même assembly que l'API), donc il reste stable quel que soit le hash git.

## 3. Tâches

### Tâche 1 — Endpoint /api/health (test d'abord)

Test à écrire d'abord (`tests/Api.Tests/SanteEndpointsTests.cs`, même structure que `TacheEndpointsTests` : constructeur primaire, `IClassFixture<WebApplicationFactory<Program>>`) :
- `Get_Health_RetourneOkAvecStatutOkEtVersionDeLAssembly`
  - `GET /api/health` ; assertion : `HttpStatusCode.OK`.
  - Lire le corps avec `JsonDocument.Parse(await reponse.Content.ReadAsStringAsync())`.
  - `Assert.Equal("ok", racine.GetProperty("statut").GetString())`.
  - `Assert.Equal(attendue, racine.GetProperty("version").GetString())` où `attendue = typeof(Program).Assembly.GetCustomAttribute<AssemblyInformationalVersionAttribute>()!.InformationalVersion` (`using System.Reflection;`, `using System.Text.Json;`).
  - `Assert.False(string.IsNullOrWhiteSpace(version))`.
  - Les deux `GetProperty` échouent si les noms ne sont pas exactement `statut` et `version`, ce qui vérifie la casse.
- Vérifier que le test échoue d'abord (404) avant d'écrire le code.

Code de production :
- Créer `src/Backend/Api/Sante/SanteEndpoints.cs` :
  - `namespace Api.Sante;`, classe statique `SanteEndpoints`, méthode d'extension `MapSanteEndpoints(this IEndpointRouteBuilder app)` renvoyant `app`.
  - `app.MapGet("/api/health", () => Results.Ok(new { statut = "ok", version }))`, avec `version` calculée une fois (champ statique) : `typeof(Program).Assembly.GetCustomAttribute<AssemblyInformationalVersionAttribute>()?.InformationalVersion ?? "inconnue"`.
  - Alternative équivalente acceptable : `record Sante(string Statut, string Version)` ; le choix du type anonyme est le plus simple.
- Modifier `Program.cs` : ajouter `using Api.Sante;` et `app.MapSanteEndpoints();`.

Critère « fini » : le test passe ; les tests existants passent toujours ; `dotnet build -warnaserror` sans avertissement. Environ 40 lignes au total.

### Tâche 2 — Vérification complète

- Pas de code. Exécuter toutes les commandes de la section 5 ; corriger uniquement ce que l'issue #3 a cassé.
- Critère « fini » : toutes les commandes de CLAUDE.md passent (backend et frontend). Si échec après 2 tentatives : `specs/3/blocage.md` et label `nightly-blocked`.

## 4. Hors périmètre

- Package HealthChecks / HealthChecks UI (interdit par la spec), `AddHealthChecks()`.
- Vérification de dépendances externes (il n'y en a pas).
- Affichage de la santé dans le frontend Angular.
- Nettoyage du suffixe `+hash` de la version, versionnage via CI, authentification de l'endpoint.
- Modification de `.github/workflows/`, `CLAUDE.md`, `.claude/`.

## 5. Plan de vérification

Commandes (CLAUDE.md ; `export PATH="$HOME/.dotnet:$PATH"` si `dotnet` est introuvable) :

```bash
dotnet restore src/Backend/App.slnx
dotnet build src/Backend/App.slnx -c Release --no-restore -warnaserror
dotnet test  src/Backend/App.slnx -c Release --no-build
cd src/Frontend && npm ci && npx ng build && npm test -- --watch=false
```

Tests manuels suggérés pour l'humain :
1. `dotnet run --project src/Backend/Api`, puis `curl -i http://localhost:<port>/api/health` : attendu `200` et `{"statut":"ok","version":"..."}`.
2. Vérifier que la version affichée correspond à celle de l'assembly (par exemple `1.0.0+<hash>`) et décider si le suffixe `+hash` convient.
3. Vérifier que `/api/taches` répond toujours (non-régression).
