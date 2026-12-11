The following component implements a counter. It consists of a button to increment the count and a label displaying the current value. It can be used within another components template.

```typescript
import {Component, Input, Output, EventEmitter} from '@angular/core';
@Component({
    selector: 'counter',
    template: `
        <button (click)="increment()">Increment</button> {{ count }}
    `
})
export class Counter {
    @Input() count: number = 0;
    @Output() countChange: EventEmitter<number> = new EventEmitter<number>();
    increment() {
        this.count++;
        this.countChange.emit(this.count);
    }
}
```

Which of the following tags correctly include this component within the template and bind its value to the local variable `localNumber`?

_(multiple correct answers possible)_

- `<counter [(ngModel)]="localNumber"></counter>`
- `<counter [(count)]="localNumber"></counter>`
- `<counter [count]="localNumber" (countChange)="localNumber=$event"></counter>`
- `<counter [count]="localNumber" (countChange)="{{localNumber}}></counter>`
- `<counter *count="localNumber">{{localNumber}}</counter>`

<details><summary>Answer</summary>

> - `<counter [(count)]="localNumber"></counter>`
> - `<counter [count]="localNumber" (countChange)="localNumber=$event"></counter>`

</details>
