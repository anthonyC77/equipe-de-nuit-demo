using System.Net;
using System.Net.Http.Json;
using Api.Taches;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Api.Tests;

public sealed class TacheEndpointsTests(WebApplicationFactory<Program> factory)
    : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient _client = factory.CreateClient();

    [Fact]
    public async Task Post_TitreValide_RetourneCreatedAvecLaTache()
    {
        var reponse = await _client.PostAsJsonAsync("/api/taches", new NouvelleTache("Écrire la spec"));

        Assert.Equal(HttpStatusCode.Created, reponse.StatusCode);
        var tache = await reponse.Content.ReadFromJsonAsync<Tache>();
        Assert.NotNull(tache);
        Assert.Equal("Écrire la spec", tache.Titre);
        Assert.False(tache.Terminee);
    }

    [Fact]
    public async Task Get_IdInconnu_RetourneNotFound()
    {
        var reponse = await _client.GetAsync("/api/taches/999999");

        Assert.Equal(HttpStatusCode.NotFound, reponse.StatusCode);
    }

    [Fact]
    public async Task Terminer_TacheExistante_LaMarqueTerminee()
    {
        var creation = await _client.PostAsJsonAsync("/api/taches", new NouvelleTache("Relire la PR"));
        var tache = await creation.Content.ReadFromJsonAsync<Tache>();

        var reponse = await _client.PutAsync($"/api/taches/{tache!.Id}/terminer", content: null);

        Assert.Equal(HttpStatusCode.OK, reponse.StatusCode);
        var terminee = await reponse.Content.ReadFromJsonAsync<Tache>();
        Assert.True(terminee!.Terminee);
    }
}
