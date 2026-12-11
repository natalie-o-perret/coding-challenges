import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/string

fn number(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_graphemes(s), fn(c) {
      list.contains(["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"], c)
    })
  let assert Ok(n) = int.parse(s)
  n
}

fn solve(source: String) -> Int {
  let assert [ranges, ids] =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim
    |> string.split("\n\n")
  let _ = ids |> string.split("\n") |> list.map(number)
  let ranges =
    ranges
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert [low, high] = string.split(line, "-")
      let low = number(low)
      let high = number(high)
      let assert True = low <= high
      #(low, high)
    })
    |> list.sort(fn(a, b) {
      case int.compare(a.0, b.0) {
        order.Eq -> int.compare(a.1, b.1)
        other -> other
      }
    })
  let #(total, _) =
    list.fold(ranges, #(0, 0), fn(state, r) {
      #(
        state.0 + int.max(0, r.1 - int.max(r.0, state.1) + 1),
        int.max(state.1, r.1 + 1),
      )
    })
  total
}

pub fn main() {
  let assert 6 = solve("2-4\n4-6\n9-9\n\n1\n2\n6\n9\n")
  let assert 2 = solve("0-0\n1-1\n0-1\n\n9\n")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
