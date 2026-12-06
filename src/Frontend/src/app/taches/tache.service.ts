import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable } from 'rxjs';
import { Tache } from './tache';

export const API_TACHES = 'http://localhost:5000/api/taches';

@Injectable({ providedIn: 'root' })
export class TacheService {
  private readonly http = inject(HttpClient);

  lister(): Observable<Tache[]> {
    return this.http.get<Tache[]>(API_TACHES);
  }

  ajouter(titre: string): Observable<Tache> {
    return this.http.post<Tache>(API_TACHES, { titre });
  }

  terminer(id: number): Observable<Tache> {
    return this.http.put<Tache>(`${API_TACHES}/${id}/terminer`, null);
  }
}
