import gleam/int
import gleam/list
import gleam/string

fn rotate(dx: Int, dy: Int, turns: Int) -> #(Int, Int) {
  case turns {
    0 -> #(dx, dy)
    _ -> rotate(0 - dy, dx, turns - 1)
  }
}

pub fn solve(source: String, part: Int) -> Int {
  let lines =
    source |> string.trim |> string.split("\n") |> list.map(string.trim)
  let initial = case part {
    1 -> #(0, 0, 1, 0)
    _ -> #(0, 0, 10, 1)
  }
  let #(x, y, _, _) =
    list.fold(lines, initial, fn(state, line) {
      let #(x, y, dx, dy) = state
      let assert [op, ..digits] = string.to_graphemes(line)
      let assert True =
        digits != []
        && list.all(digits, fn(c) { string.contains("0123456789", c) })
      let assert Ok(n) = int.parse(string.concat(digits))
      case op {
        "L" | "R" -> {
          let assert True = n % 90 == 0
          let turns = case op {
            "L" -> n / 90
            _ -> 0 - n / 90
          }
          let #(a, b) = rotate(dx, dy, { turns % 4 + 4 } % 4)
          #(x, y, a, b)
        }
        "F" -> #(x + n * dx, y + n * dy, dx, dy)
        _ -> {
          let #(a, b) = case op {
            "N" -> #(0, n)
            "S" -> #(0, 0 - n)
            "E" -> #(n, 0)
            "W" -> #(0 - n, 0)
            _ -> panic as "Invalid navigation operation"
          }
          case part {
            1 -> #(x + a, y + b, dx, dy)
            _ -> #(x, y, dx + a, dy + b)
          }
        }
      }
    })
  int.absolute_value(x) + int.absolute_value(y)
}

pub fn check() {
  let assert 25 = solve("F10\nN3\nF7\nR90\nF11", 1)
  let assert 286 = solve("F10\nN3\nF7\nR90\nF11", 2)
  let assert 2 = solve("L450\nF2", 1)
}
