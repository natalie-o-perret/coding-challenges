import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/string

fn at(items: List(a), index: Int) -> a {
  case items, index {
    [v, ..], 0 -> v
    [_, ..rest], n if n > 0 -> at(rest, n - 1)
    _, _ -> panic as "index out of bounds"
  }
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  let assert True = n >= 0
  n
}

fn modulo(a: Int, b: Int) -> Int {
  let assert Ok(n) = int.modulo(a, b)
  n
}

fn walk(
  remaining: Int,
  x: Int,
  y: Int,
  dx: Int,
  dy: Int,
  seen: dict.Dict(#(Int, Int), Nil),
  first: option.Option(Int),
) {
  case remaining {
    0 -> #(x, y, seen, first)
    _ -> {
      let x = x + dx
      let y = y + dy
      let first = case first, dict.has_key(seen, #(x, y)) {
        option.None, True ->
          option.Some(int.absolute_value(x) + int.absolute_value(y))
        _, _ -> first
      }
      walk(remaining - 1, x, y, dx, dy, dict.insert(seen, #(x, y), Nil), first)
    }
  }
}

fn solve(source: String, part: Int) -> String {
  let #(x, y, _, _, first) =
    source
    |> string.trim
    |> string.split(",")
    |> list.fold(
      #(0, 0, 0, dict.from_list([#(#(0, 0), Nil)]), option.None),
      fn(state, token) {
        let #(x, y, d, seen, first) = state
        let t = string.trim(token)
        let turn = string.slice(t, 0, 1)
        let assert True = turn == "R" || turn == "L"
        let d =
          modulo(
            d
              + case turn {
              "R" -> 1
              _ -> 3
            },
            4,
          )
        let #(dx, dy) = at([#(0, 1), #(1, 0), #(0, -1), #(-1, 0)], d)
        let #(x, y, seen, first) =
          walk(number(string.drop_start(t, 1)), x, y, dx, dy, seen, first)
        #(x, y, d, seen, first)
      },
    )
  int.to_string(case part {
    1 -> int.absolute_value(x) + int.absolute_value(y)
    _ -> {
      let assert option.Some(n) = first
      n
    }
  })
}

pub fn main() {
  let assert True = solve("R8, R4, R4, R8", 2) == at(["8", "4"], 2 - 1)
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
