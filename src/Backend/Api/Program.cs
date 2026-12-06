using Api.Taches;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddSingleton<ITacheStore, TacheStoreEnMemoire>();
builder.Services.AddCors(options =>
    options.AddDefaultPolicy(policy =>
        policy.WithOrigins("http://localhost:4200").AllowAnyHeader().AllowAnyMethod()));

var app = builder.Build();

app.UseCors();

app.MapTacheEndpoints();

app.Run();

// Rend Program accessible à WebApplicationFactory dans les tests d'intégration
public partial class Program;
