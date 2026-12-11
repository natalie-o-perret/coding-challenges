import aoc2022/util as u
import gleam/list
import gleam/string

pub fn from_snafu(s: String) -> Int {
  string.to_graphemes(s)
  |> list.fold(0, fn(n, c) {
    n
    * 5
    + case c {
      "2" -> 2
      "1" -> 1
      "0" -> 0
      "-" -> -1
      "=" -> -2
      _ -> panic as "Invalid SNAFU digit"
    }
  })
}

fn digits(n: Int, out: List(String)) -> String {
  case n {
    0 -> string.join(out, "")
    _ -> {
      let d = u.modulo(n + 2, 5) - 2
      let c = case d {
        2 -> "2"
        1 -> "1"
        0 -> "0"
        -1 -> "-"
        _ -> "="
      }
      digits({ n - d } / 5, [c, ..out])
    }
  }
}

pub fn to_snafu(n: Int) -> String {
  case n {
    0 -> "0"
    _ -> digits(n, [])
  }
}

pub fn solve(s: String, _part: Int) -> String {
  u.lines(s) |> list.map(from_snafu) |> u.sum |> to_snafu
}

pub fn self_test(_part: Int) {
  let assert "2=-1=0" = to_snafu(4890)
  let assert -3 = from_snafu(to_snafu(-3))
  Nil
}
