import { ChangeDetectionStrategy, Component, OnInit, computed, inject, signal } from '@angular/core';
import { Tache } from './tache';
import { TacheService } from './tache.service';

@Component({
  selector: 'app-liste-taches',
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <h1>Mes tâches</h1>
    <p class="compteur" role="status">{{ libelleRestantes() }}</p>

    <form (submit)="ajouter($event, titre.value); titre.value = ''">
      <label for="titre">Nouvelle tâche</label>
      <input id="titre" #titre name="titre" autocomplete="off" />
      <button type="submit">Ajouter</button>
    </form>

    <ul>
      @for (tache of taches(); track tache.id) {
        <li [class.terminee]="tache.terminee">
          <span>{{ tache.titre }}</span>
          @if (!tache.terminee) {
            <button type="button" (click)="terminer(tache.id)">Terminer</button>
          }
        </li>
      } @empty {
        <li class="vide">Aucune tâche pour l'instant.</li>
      }
    </ul>
  `,
  styles: `
    .terminee span { text-decoration: line-through; opacity: .6; }
    .vide { font-style: italic; }
  `,
})
export class ListeTaches implements OnInit {
  private readonly service = inject(TacheService);
  protected readonly taches = signal<Tache[]>([]);
  private readonly restantes = computed(() => this.taches().filter((t) => !t.terminee).length);
  protected readonly libelleRestantes = computed(() => {
    const n = this.restantes();
    const pluriel = n > 1 ? 's' : '';
    return `${n} tâche${pluriel} restante${pluriel}`;
  });

  ngOnInit(): void {
    this.service.lister().subscribe((taches) => this.taches.set(taches));
  }

  protected ajouter(event: Event, titre: string): void {
    event.preventDefault();
    this.service.ajouter(titre).subscribe((tache) => this.taches.update((liste) => [...liste, tache]));
  }

  protected terminer(id: number): void {
    this.service
      .terminer(id)
      .subscribe((maj) => this.taches.update((liste) => liste.map((t) => (t.id === maj.id ? maj : t))));
  }
}
