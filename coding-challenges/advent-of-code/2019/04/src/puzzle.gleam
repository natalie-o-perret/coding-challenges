import gleam/int
import gleam/list
import gleam/string

fn valid(number: Int, part: Int) -> Bool {
  let digits =
    int.to_string(number)
    |> string.to_graphemes
    |> list.map(fn(s) {
      let assert Ok(n) = int.parse(s)
      n
    })
  list.length(digits) == 6
  && { digits |> list.window_by_2 |> list.all(fn(p) { p.0 <= p.1 }) }
  && {
    digits
    |> list.chunk(fn(x) { x })
    |> list.any(fn(g) {
      case part {
        1 -> list.length(g) >= 2
        _ -> list.length(g) == 2
      }
    })
  }
}

pub fn solve(text: String, part: Int) -> String {
  let assert [a, b] = text |> string.trim |> string.split("-")
  let assert Ok(lo) = int.parse(a)
  let assert Ok(hi) = int.parse(b)
  let assert True = lo >= 100_000 && lo <= hi && hi <= 999_999
  int.range(lo, hi + 1, 0, fn(total, n) {
    case valid(n, part) {
      True -> total + 1
      False -> total
    }
  })
  |> int.to_string
}

pub fn check() -> Bool {
  valid(111_111, 1)
  && !valid(223_450, 1)
  && !valid(123_789, 1)
  && !valid(111_111, 2)
  && valid(112_233, 2)
  && valid(111_122, 2)
  && !valid(123_444, 2)
}
