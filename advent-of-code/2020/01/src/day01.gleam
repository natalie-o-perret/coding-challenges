import gleam/int
import gleam/list
import gleam/string

fn choose(
  ns: List(Int),
  count: Int,
  target: Int,
  product: Int,
) -> Result(Int, Nil) {
  case count, target, ns {
    0, 0, _ -> Ok(product)
    0, _, _ -> Error(Nil)
    _, _, [] -> Error(Nil)
    _, _, [n, ..rest] ->
      case choose(rest, count - 1, target - n, product * n) {
        Ok(value) -> Ok(value)
        Error(_) -> choose(rest, count, target, product)
      }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let ns =
    text
    |> string.trim_end
    |> string.split("\n")
    |> list.map(fn(s) {
      let s = string.trim_end(s)
      let assert True =
        s != ""
        && list.all(string.to_graphemes(s), fn(c) {
          string.contains("0123456789", c)
        })
      let assert Ok(n) = int.parse(s)
      n
    })
  let assert Ok(value) = choose(ns, part + 1, 2020, 1)
    as "No expense combination"
  value
}
