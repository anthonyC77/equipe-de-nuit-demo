using System.Collections.Concurrent;

namespace Api.Taches;

public interface ITacheStore
{
    IReadOnlyList<Tache> Lister();
    Tache? Trouver(int id);
    Tache Ajouter(string titre);
    Tache? Terminer(int id);
}

public sealed class TacheStoreEnMemoire : ITacheStore
{
    private readonly ConcurrentDictionary<int, Tache> _taches = new();
    private int _dernierId;

    public IReadOnlyList<Tache> Lister() =>
        _taches.Values.OrderBy(t => t.Id).ToList();

    public Tache? Trouver(int id) =>
        _taches.TryGetValue(id, out var tache) ? tache : null;

    public Tache Ajouter(string titre)
    {
        var id = Interlocked.Increment(ref _dernierId);
        var tache = new Tache(id, titre, Terminee: false);
        _taches[id] = tache;
        return tache;
    }

    public Tache? Terminer(int id)
    {
        if (!_taches.TryGetValue(id, out var tache))
        {
            return null;
        }

        var terminee = tache with { Terminee = true };
        _taches[id] = terminee;
        return terminee;
    }
}
