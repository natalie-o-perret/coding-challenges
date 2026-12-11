A service named `UserService` has the following method prototype:

```typescript
getCurrentUsername(): Observable<string>;
```

The service is accessed inside a component to return the current username:
```typescript
const usernameObservable: Observable<string> = this.userService.getCurrentUsername();
let username: string;
```

Select the statements that would correctly display the `username` when included in the component and template.

- In the template: `{{ usernameObservable }}`
- In the template: `{{ usernameObservable | async }}`
- In the component: `this.usernameObservable.subscribe(username => this.username = username);`
- In the template: `{{ username }}`
- In the component: `this.usernameObservable.toPromise().then(username => this.username = username);`
- In the template: `{{ username }}`
- In the component: `this.username = this.usernameObservable.first();`
- In the template: `{{ username }}`

<details><summary>Answer</summary>

> - In the template: `{{ usernameObservable | async }}`
> - In the component: `this.usernameObservable.subscribe(username => this.username = username);`
>   In the template: `{{ username }}`
> - In the component: `this.usernameObservable.toPromise().then(username => this.username = username);`
>   In the template: `{{ username }}`

</details>
