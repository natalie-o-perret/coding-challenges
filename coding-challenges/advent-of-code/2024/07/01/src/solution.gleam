import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn lines(s: String) -> List(String) {
  string.split(string.replace(s, "\r", ""), "\n")
  |> list.filter(fn(l) { string.trim(l) != "" })
}

fn parse_number(s: String) -> Int {
  let assert Ok(n) = int.parse(string.trim(s))
  n
}

fn numbers(s: String) -> List(Int) {
  string.replace(s, "\t", " ")
  |> string.split(" ")
  |> list.filter(fn(s) { s != "" })
  |> list.map(parse_number)
}

fn scale(n: Int, factor: Int) -> Int {
  case factor > n {
    True -> factor
    False -> scale(n, factor * 10)
  }
}

fn possible(target: Int, ns: List(Int), concat: Bool) -> Bool {
  case ns {
    [] -> panic as "empty equation"
    [n] -> target == n
    [n, ..rest] -> {
      let factor = scale(n, 10)
      { target >= n && possible(target - n, rest, concat) }
      || { n == 0 && target == 0 }
      || { n != 0 && target % n == 0 && possible(target / n, rest, concat) }
      || {
        concat
        && target % factor == n
        && possible(target / factor, rest, concat)
      }
    }
  }
}

pub fn solve(source: String, part2: Bool) -> Int {
  list.fold(lines(source), 0, fn(total, line) {
    let assert [target, values] = string.split(line, ":")
    let target = parse_number(target)
    let ns = numbers(values)
    let assert True =
      target >= 0 && !list.is_empty(ns) && list.all(ns, fn(n) { n >= 0 })
    case possible(target, list.reverse(ns), part2) {
      True -> total + target
      False -> total
    }
  })
}

pub fn main() {
  let assert 30 =
    solve("10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n", False)
  let assert 168 =
    solve("10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n", True)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
