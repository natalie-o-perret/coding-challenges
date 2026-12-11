import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn require(condition: Bool) {
  let assert True = condition
  Nil
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  n
}

fn ring(n: Int, r: Int) -> Int {
  case { 2 * r + 1 } * { 2 * r + 1 } >= n {
    True -> r
    False -> ring(n, r + 1)
  }
}

fn neighbors(cells: Dict(#(Int, Int), Int), x: Int, y: Int) -> Int {
  list.fold([-1, 0, 1], 0, fn(sum, ox) {
    sum
    + list.fold([-1, 0, 1], 0, fn(s, oy) {
      s
      + case dict.get(cells, #(x + ox, y + oy)) {
        Ok(v) -> v
        Error(_) -> 0
      }
    })
  })
}

fn spiral(
  cells: Dict(#(Int, Int), Int),
  x: Int,
  y: Int,
  length: Int,
  direction: Int,
  remaining: Int,
  n: Int,
) -> Int {
  let #(dx, dy) = case direction {
    0 -> #(1, 0)
    1 -> #(0, 1)
    2 -> #(-1, 0)
    _ -> #(0, -1)
  }
  let x = x + dx
  let y = y + dy
  let value = neighbors(cells, x, y)
  case value > n {
    True -> value
    False -> {
      let end = remaining == 1
      let length = case end && direction % 2 == 1 {
        True -> length + 1
        False -> length
      }
      spiral(
        dict.insert(cells, #(x, y), value),
        x,
        y,
        length,
        case end {
          True -> { direction + 1 } % 4
          False -> direction
        },
        case end {
          True -> length
          False -> remaining - 1
        },
        n,
      )
    }
  }
}

fn solve(source: String, part: Int) -> String {
  let n = number(string.trim(source))
  require(n > 0)
  case part {
    1 -> {
      let r = ring(n, 0)
      case r {
        0 -> 0
        _ ->
          r
          + int.absolute_value(
            { { 2 * r + 1 } * { 2 * r + 1 } - n } % { 2 * r } - r,
          )
      }
    }
    _ -> spiral(dict.from_list([#(#(0, 0), 1)]), 0, 0, 1, 0, 1, n)
  }
  |> int.to_string
}

pub fn main() {
  let assert "2" = solve("1", 2)
  let assert "23" = solve("12", 2)

  let assert "25" = solve("23", 2)
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
