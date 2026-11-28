import { Component } from "@angular/core";

@Component({
  selector: "app-root",
  standalone: true,
  template: `
    <main style="font-family: system-ui; text-align: center; margin-top: 3rem">
      <h1>__TITLE__</h1>
      <button type="button" (click)="count = count + 1">Count: {{ count }}</button>
    </main>
  `,
})
export class AppComponent {
  count = 0;
}
