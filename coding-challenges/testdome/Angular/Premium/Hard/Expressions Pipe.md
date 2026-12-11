Which of the following expressions can be used to display the value of the number `3.50053` as `$3.50`?

_(multiple correct answers possible)_

- `${{3.50053 | currency:'USD':false:'.2-2'}}`
- `{{3.50053 | currency:'USD':true:'.2-2'}}`
- `${{3.50053 | number:'1.2-2'}}`
- `{{3.50053 | number:'1.2-2' | currency:'USD'}}`
- `${{3.50053 | currency:'USD':true:'1.2-2' | slice:1 }}`

<details><summary>Answer</summary>

> - `{{3.50053 | currency:'USD':true:'.2-2'}}`
> - `${{3.50053 | number:'1.2-2'}}

</details>
