A template component has the following class definition and styles available to it:

```typescript
import { Component } from '@angular/core';
@Component({
    selector: 'demo-app',
    templateUrl: 'app/app.component.html',
    pipes: []
})
export class AppComponent {
    constructor() {
        this.borders = true;
        this.bordersStyle = 'solid-border';
    }
    toggleBorder() {
        this.borders = !this.borders;
        this.bordersStyle = this.borders ? 'solid-border' : 'dashed-border';
    }
}
```

```css
.solid-border { border-style: solid; }
.dashed-border { border-style: dashed; }
```

Which of the following definitions can be used to toggle between the different `border` classes on the `div` tag?

_(multiple correct answers possible)_

- `<div (click)="toggleBorder()" [ngClass]="bordersStyle">bordered element</div>`
- `<div (click)="toggleBorder()" [class]="bordersStyle">bordered element</div>`
- `<div (click)="toggleBorder()" *ngIf="bordersStyle">bordered element</div>`
- `<div (click)="toggleBorder()" [bordersStyle]="!toggleBorder">bordered element</div>`
- `<div (click)="toggleBorder()" [(ngModel)]="bordersStyle">bordered element</div>`

<details><summary>Answer</summary>

> - `<div (click)="toggleBorder()" [ngClass]="bordersStyle">bordered element</div>`
> - `<div (click)="toggleBorder()" [class]="bordersStyle">bordered element</div>`

</details>
