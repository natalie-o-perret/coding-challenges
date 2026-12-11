import aoc
import gleam/io
import gleam/list
import gleam/string

fn at(items: List(a), index: Int) -> a {
  case items, index {
    [v, ..], 0 -> v
    [_, ..rest], n if n > 0 -> at(rest, n - 1)
    _, _ -> panic as "index out of bounds"
  }
}

fn solve(source: String, part: Int) -> String {
  let board =
    case part {
      1 -> ["123", "456", "789"]
      _ -> ["  1  ", " 234 ", "56789", " ABC ", "  D  "]
    }
    |> list.map(string.to_graphemes)
  let #(x, y) = case part {
    1 -> #(1, 1)
    _ -> #(0, 2)
  }
  let #(_, _, code) =
    source
    |> string.trim
    |> string.split("\n")
    |> list.fold(#(x, y, ""), fn(state, line) {
      let #(x, y, code) = state
      let #(x, y) =
        line
        |> string.trim_end
        |> string.to_graphemes
        |> list.fold(#(x, y), fn(p, c) {
          let #(x, y) = p
          let #(dx, dy) = case c {
            "U" -> #(0, -1)
            "D" -> #(0, 1)
            "L" -> #(-1, 0)
            "R" -> #(1, 0)
            _ -> panic as "invalid direction"
          }
          let a = x + dx
          let b = y + dy
          case
            a >= 0
            && b >= 0
            && b < list.length(board)
            && a < list.length(at(board, 0))
          {
            True ->
              case at(at(board, b), a) {
                " " -> p
                _ -> #(a, b)
              }
            False -> p
          }
        })
      #(x, y, code <> at(at(board, y), x))
    })
  code
}

pub fn main() {
  let assert True =
    solve("ULL\nRRDDD\nLURDL\nUUUUD", 2) == at(["1985", "5DB3"], 2 - 1)
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
