import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn popcount(n: Int, count: Int) -> Int {
  case n {
    0 -> count
    _ -> popcount(int.bitwise_and(n, n - 1), count + 1)
  }
}

fn rows(row: Int, mask: Int, width: Int, n: Int, safe: Int) -> Int {
  case n {
    0 -> safe
    _ -> {
      let next =
        int.bitwise_and(
          int.bitwise_exclusive_or(
            int.bitwise_shift_left(row, 1),
            int.bitwise_shift_right(row, 1),
          ),
          mask,
        )
      rows(next, mask, width, n - 1, safe + width - popcount(row, 0))
    }
  }
}

fn solve(source: String, n: Int) -> Int {
  let text = string.trim(source)
  let assert True = text != "" && n >= 0
  let chars = string.to_graphemes(text)
  let row =
    list.fold(chars, 0, fn(acc, c) {
      let assert True = c == "." || c == "^"
      int.bitwise_shift_left(acc, 1)
      + case c {
        "^" -> 1
        _ -> 0
      }
    })
  let width = list.length(chars)
  rows(row, int.bitwise_shift_left(1, width) - 1, width, n, 0)
}

pub fn main() {
  let assert 38 = solve(".^^.^.^^^^", 10)
  let assert 1 = solve("^", 2)
  let assert 126 = solve("^" <> string.repeat(".", 63) <> "^", 2)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), 400_000)))
}
