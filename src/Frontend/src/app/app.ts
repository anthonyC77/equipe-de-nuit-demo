import { Component } from '@angular/core';
import { ListeTaches } from './taches/liste-taches';

@Component({
  imports: [ListeTaches],
  selector: 'app-root',
  template: `<main><app-liste-taches /></main>`,
})
export class App {}
