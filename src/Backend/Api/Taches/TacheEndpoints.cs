namespace Api.Taches;

public static class TacheEndpoints
{
    public static IEndpointRouteBuilder MapTacheEndpoints(this IEndpointRouteBuilder app)
    {
        var groupe = app.MapGroup("/api/taches");

        groupe.MapGet("/", (ITacheStore store) => Results.Ok(store.Lister()));

        groupe.MapGet("/{id:int}", (int id, ITacheStore store) =>
            store.Trouver(id) is { } tache ? Results.Ok(tache) : Results.NotFound());

        // NB : volontairement sans validation du titre — c'est l'issue de démo n°1 pour l'équipe de nuit.
        groupe.MapPost("/", (NouvelleTache nouvelle, ITacheStore store) =>
        {
            var tache = store.Ajouter(nouvelle.Titre);
            return Results.Created($"/api/taches/{tache.Id}", tache);
        });

        groupe.MapPut("/{id:int}/terminer", (int id, ITacheStore store) =>
            store.Terminer(id) is { } tache ? Results.Ok(tache) : Results.NotFound());

        return app;
    }
}
