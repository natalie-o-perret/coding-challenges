import gleam/int
import gleam/list
import gleam/string

fn natural(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_graphemes(s), fn(c) {
      string.contains("0123456789", c)
    })
  let assert Ok(n) = int.parse(s)
  let assert True = n > 0
  n
}

fn pair(values: List(Int), target: Int) -> Bool {
  case values {
    [] -> False
    [a, ..rest] -> list.contains(rest, target - a) || pair(rest, target)
  }
}

fn invalid(window: List(Int), rest: List(Int)) -> Int {
  let assert [n, ..tail] = rest as "No invalid number"
  case pair(window, n) {
    False -> n
    True -> invalid(list.append(list.drop(window, 1), [n]), tail)
  }
}

fn span(
  rest: List(Int),
  target: Int,
  total: Int,
  count: Int,
  lo: Int,
  hi: Int,
) -> Result(Int, Nil) {
  case rest {
    [] -> Error(Nil)
    [n, ..tail] -> {
      let total = total + n
      let lo = int.min(lo, n)
      let hi = int.max(hi, n)
      case total == target && count >= 1, total >= target {
        True, _ -> Ok(lo + hi)
        _, True -> Error(Nil)
        _, _ -> span(tail, target, total, count + 1, lo, hi)
      }
    }
  }
}

fn weakness(values: List(Int), target: Int) -> Int {
  let assert [n, ..tail] = values as "No contiguous range"
  case span(values, target, 0, 0, n, n) {
    Ok(answer) -> answer
    Error(_) -> weakness(tail, target)
  }
}

pub fn solve(source: String, part: Int, preamble: Int) -> Int {
  let values =
    source
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(s) { natural(string.trim(s)) })
  let assert True = preamble >= 2 && list.length(values) > preamble
  let n = invalid(list.take(values, preamble), list.drop(values, preamble))
  case part {
    1 -> n
    _ -> weakness(values, n)
  }
}

pub fn check() {
  let s =
    "35\n20\n15\n25\n47\n40\n62\n55\n65\n95\n102\n117\n150\n182\n127\n219\n299\n277\n309\n576"
  let assert 127 = solve(s, 1, 5)
  let assert 62 = solve(s, 2, 5)
  let assert 10 = solve("1\n2\n3\n4\n5\n10", 1, 5)
}
