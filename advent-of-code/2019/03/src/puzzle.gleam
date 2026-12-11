import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

type Point =
  #(Int, Int)

fn walk(
  n: Int,
  p: Point,
  d: Point,
  steps: Int,
  seen: Dict(Point, Int),
) -> #(Point, Int, Dict(Point, Int)) {
  case n {
    0 -> #(p, steps, seen)
    _ -> {
      let next = #(p.0 + d.0, p.1 + d.1)
      let seen = case next == #(0, 0) || dict.has_key(seen, next) {
        True -> seen
        False -> dict.insert(seen, next, steps + 1)
      }
      walk(n - 1, next, d, steps + 1, seen)
    }
  }
}

fn trace(line: String) -> Dict(Point, Int) {
  let #(_, _, seen) =
    line
    |> string.split(",")
    |> list.fold(#(#(0, 0), 0, dict.new()), fn(state, token) {
      let assert Ok(#(direction, count)) = string.pop_grapheme(token)
      let assert Ok(n) = int.parse(count)
      let assert True = n >= 0
      let d = case direction {
        "U" -> #(0, 1)
        "D" -> #(0, -1)
        "L" -> #(-1, 0)
        "R" -> #(1, 0)
        _ -> panic as "invalid direction"
      }
      walk(n, state.0, d, state.1, state.2)
    })
  seen
}

pub fn solve(text: String, part: Int) -> String {
  let assert [a, b] =
    text |> string.trim |> string.replace("\r", "") |> string.split("\n")
  let a = trace(a)
  let b = trace(b)
  let candidates =
    a
    |> dict.to_list
    |> list.filter_map(fn(entry) {
      let #(p, n) = entry
      case dict.get(b, p) {
        Error(_) -> Error(Nil)
        Ok(m) ->
          Ok(case part {
            1 -> int.absolute_value(p.0) + int.absolute_value(p.1)
            _ -> n + m
          })
      }
    })
  let assert Ok(answer) = list.reduce(candidates, int.min)
  int.to_string(answer)
}

pub fn check() -> Bool {
  solve("R8,U5,L5,D3\nU7,R6,D4,L4", 1) == "6"
  && solve("R8,U5,L5,D3\nU7,R6,D4,L4", 2) == "30"
  && dict.get(trace("R2,L2,R2"), #(1, 0)) == Ok(1)
}
