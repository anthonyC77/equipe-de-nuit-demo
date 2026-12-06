import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { TestBed } from '@angular/core/testing';
import { ListeTaches } from './liste-taches';
import { API_TACHES } from './tache.service';

describe('ListeTaches', () => {
  let http: HttpTestingController;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [ListeTaches],
      providers: [provideHttpClient(), provideHttpClientTesting()],
    }).compileComponents();
    http = TestBed.inject(HttpTestingController);
  });

  afterEach(() => http.verify());

  it('affiche les tâches renvoyées par l’API', async () => {
    const fixture = TestBed.createComponent(ListeTaches);
    fixture.detectChanges();

    http.expectOne(API_TACHES).flush([
      { id: 1, titre: 'Écrire la spec', terminee: false },
      { id: 2, titre: 'Relire la PR', terminee: true },
    ]);
    await fixture.whenStable();
    fixture.detectChanges();

    const items = (fixture.nativeElement as HTMLElement).querySelectorAll('li');
    expect(items.length).toBe(2);
    expect(items[0].textContent).toContain('Écrire la spec');
    expect(items[1].classList).toContain('terminee');
  });

  it('affiche un message quand la liste est vide', async () => {
    const fixture = TestBed.createComponent(ListeTaches);
    fixture.detectChanges();

    http.expectOne(API_TACHES).flush([]);
    await fixture.whenStable();
    fixture.detectChanges();

    expect((fixture.nativeElement as HTMLElement).querySelector('.vide')?.textContent).toContain('Aucune tâche');
  });
});
