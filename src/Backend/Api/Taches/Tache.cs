namespace Api.Taches;

public sealed record Tache(int Id, string Titre, bool Terminee);

public sealed record NouvelleTache(string Titre);
