Considering the following code:

```typescript
@Injectable()
class NameService {
  name: string = 'Max';
}

@Component({
  selector: 'cat',
  template: ''
})
class CatComponent {
  constructor(private nameService: NameService) {}
}

@Component({
  selector: 'dog',
  template: '',
  providers: [NameService]
})
class DogComponent {
  constructor(private nameService: NameService) {}
}

@Component({
  selector: 'pet',
  template: `
    <cat></cat>
    <dog></dog>
  `
})
class PetComponent {
  constructor(private nameService: NameService) {
    this.nameService.name = 'Bella';
  }
}

@NgModule({
  declarations: [
    PetComponent,
    CatComponent,
    DogComponent
  ],
  providers: [
    NameService
  ]
})
class PetStoreModule {}
```

Select the statements that are correct.

_(multiple correct answers possible)_

- The `CatComponent` instance of the `nameService` has the name `Max`.
- The `DogComponent` instance of the `nameService` has the name `Max`.
- The `PetComponent` instance of the `nameService` has the name `Max`.
- The `PetComponent` and the `CatComponent` share the same instance of the `nameService`.
- The `PetComponent` and the `DogComponent` share the same instance of the `nameService`.

<details><summary>Answer</summary>

> - The `DogComponent` instance of the `nameService` has the name `"Max"`.
> - The `PetComponent` and the `CatComponent` share the same instance of the `nameService`.

</details>
