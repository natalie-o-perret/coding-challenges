Consider the following component:

```csharp
import { Component, Input } from '@angular/core';

@Component({
  selector: 'clothes',
  template: `
  <ul>
    <li *ngFor="let item of items">
      {{ item }}
    </li>
  </ul>
  
  <p *ngIf="items.length > 2">We stock lots of clothes!</p>
  `,
})
export class ClothesComponent  {
  @Input() items = ['Shirts', 'Pants', 'Hoodies'];
}
```

Select the statements about its use (in another components template) that are correct.

_(multiple correct answers possible)_

- `<clothes></clothes>` will display: "Shirts", "Pants", "Hoodies" and "We stock lots of clothes!".
- `<clothes items = "['Hats']"></clothes>` will display: `"Hats"`.
- `<clothes [items] = "['Hats']"></clothes>` will display: `"Hats"`.
- `<clothes [items] = "'Shirts'"></clothes>` will display: `"Shirts"`.
- `<clothes [items] = "['Shirts', 'Hats', 'Hoodies']"></clothes>` will display: `"Shirts"`, `"Hats"`, `"Hoodies"` and `"We stock lots of clothes!"`.

<details><summary>Answer</summary>

> - `<clothes></clothes>` will display: "Shirts", "Pants", "Hoodies" and "We stock lots of clothes!".
> - `<clothes [items] = "['Hats']"></clothes>` will display: `"Hats"`.
> - `<clothes [items] = "['Shirts', 'Hats', 'Hoodies']"></clothes>` will display: `"Shirts"`, `"Hats"`, `"Hoodies"` and `"We stock lots of clothes!"`.

</details>
