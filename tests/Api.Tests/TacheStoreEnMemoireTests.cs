using Api.Taches;

namespace Api.Tests;

public sealed class TacheStoreEnMemoireTests
{
    [Fact]
    public void Ajouter_DeuxTaches_AttribueDesIdsCroissants()
    {
        var store = new TacheStoreEnMemoire();

        var premiere = store.Ajouter("A");
        var seconde = store.Ajouter("B");

        Assert.True(seconde.Id > premiere.Id);
        Assert.Equal(2, store.Lister().Count);
    }

    [Fact]
    public void Terminer_IdInconnu_RetourneNull()
    {
        var store = new TacheStoreEnMemoire();

        Assert.Null(store.Terminer(42));
    }
}
