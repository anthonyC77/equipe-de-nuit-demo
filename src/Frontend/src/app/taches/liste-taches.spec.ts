import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ListeTaches } from './liste-taches';
import { Tache } from './tache';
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

  async function afficherAvec(taches: Tache[]): Promise<string | undefined> {
    const fixture = TestBed.createComponent(ListeTaches);
    fixture.detectChanges();
    http.expectOne(API_TACHES).flush(taches);
    await fixture.whenStable();
    fixture.detectChanges();
    return (fixture.nativeElement as HTMLElement).querySelector('.compteur')?.textContent?.trim();
  }

  it('affiche « 0 tâche restante » quand la liste est vide', async () => {
    expect(await afficherAvec([])).toBe('0 tâche restante');
  });

  it('affiche « 1 tâche restante » avec une seule tâche non terminée', async () => {
    expect(await afficherAvec([{ id: 1, titre: 'A', terminee: false }])).toBe('1 tâche restante');
  });

  it('affiche « N tâches restantes » avec plusieurs tâches non terminées', async () => {
    const texte = await afficherAvec([
      { id: 1, titre: 'A', terminee: false },
      { id: 2, titre: 'B', terminee: false },
      { id: 3, titre: 'C', terminee: true },
    ]);
    expect(texte).toBe('2 tâches restantes');
  });

  it('ne compte pas les tâches terminées', async () => {
    const texte = await afficherAvec([
      { id: 1, titre: 'A', terminee: true },
      { id: 2, titre: 'B', terminee: true },
    ]);
    expect(texte).toBe('0 tâche restante');
  });

  function compteur(fixture: ComponentFixture<ListeTaches>): string | undefined {
    return (fixture.nativeElement as HTMLElement).querySelector('.compteur')?.textContent?.trim();
  }

  it('met à jour le compteur après « Terminer » sans recharger la liste', async () => {
    const fixture = TestBed.createComponent(ListeTaches);
    fixture.detectChanges();
    http.expectOne(API_TACHES).flush([
      { id: 1, titre: 'A', terminee: false },
      { id: 2, titre: 'B', terminee: false },
    ]);
    await fixture.whenStable();
    fixture.detectChanges();
    expect(compteur(fixture)).toBe('2 tâches restantes');

    const bouton = (fixture.nativeElement as HTMLElement).querySelector('li button') as HTMLButtonElement;
    bouton.click();
    http
      .expectOne({ method: 'PUT', url: `${API_TACHES}/1/terminer` })
      .flush({ id: 1, titre: 'A', terminee: true });
    await fixture.whenStable();
    fixture.detectChanges();

    expect(compteur(fixture)).toBe('1 tâche restante');
  });

  it('met à jour le compteur après « Ajouter »', async () => {
    const fixture = TestBed.createComponent(ListeTaches);
    fixture.detectChanges();
    http.expectOne(API_TACHES).flush([]);
    await fixture.whenStable();
    fixture.detectChanges();
    expect(compteur(fixture)).toBe('0 tâche restante');

    const racine = fixture.nativeElement as HTMLElement;
    (racine.querySelector('input') as HTMLInputElement).value = 'Nouvelle';
    (racine.querySelector('button[type="submit"]') as HTMLButtonElement).click();
    http.expectOne({ method: 'POST', url: API_TACHES }).flush({ id: 3, titre: 'Nouvelle', terminee: false });
    await fixture.whenStable();
    fixture.detectChanges();

    expect(compteur(fixture)).toBe('1 tâche restante');
  });
});
