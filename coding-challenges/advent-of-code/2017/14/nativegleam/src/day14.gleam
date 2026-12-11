import aoc2017/knot
import gleam/int
import gleam/list
import gleam/set
import gleam/string

fn flood(cells, pending) {
  case pending {
    [] -> cells
    [n, ..rest] -> {
      let horizontal = case n % 128 {
        0 -> [n + 1]
        127 -> [n - 1]
        _ -> [n - 1, n + 1]
      }
      let #(cells, pending) =
        list.fold(
          [n - 128, n + 128, ..horizontal],
          #(cells, rest),
          fn(state, other) {
            let #(cells, pending) = state
            case set.contains(cells, other) {
              True -> #(set.delete(cells, other), [other, ..pending])
              False -> state
            }
          },
        )
      flood(cells, pending)
    }
  }
}

fn groups(cells, count) {
  case set.to_list(cells) {
    [] -> count
    [n, ..] -> groups(flood(set.delete(cells, n), [n]), count + 1)
  }
}

pub fn region_count(cells: List(Int)) -> Int {
  groups(set.from_list(cells), 0)
}

fn strip_newlines(s) {
  case string.ends_with(s, "\n") || string.ends_with(s, "\r") {
    True -> strip_newlines(string.drop_end(s, 1))
    False -> s
  }
}

pub fn solve(source: String, part: Int) -> Int {
  let key = strip_newlines(source)
  let assert True =
    key != "" && !string.contains(key, "\n") && !string.contains(key, "\r")
  let cells =
    int.range(0, 128, [], fn(cells, y) {
      let bytes =
        list.index_map(knot.hash(key <> "-" <> int.to_string(y)), fn(b, i) {
          #(b, i)
        })
      list.fold(bytes, cells, fn(cells, entry) {
        let #(byte, i) = entry
        int.range(0, 8, cells, fn(cells, bit) {
          case int.bitwise_and(byte, int.bitwise_shift_right(128, bit)) != 0 {
            True -> [y * 128 + i * 8 + bit, ..cells]
            False -> cells
          }
        })
      })
    })
  case part {
    1 -> list.length(cells)
    _ -> region_count(cells)
  }
}
