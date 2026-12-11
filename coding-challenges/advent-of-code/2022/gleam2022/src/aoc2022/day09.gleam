import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/string

fn follow(head: #(Int, Int), rest: List(#(Int, Int))) -> List(#(Int, Int)) {
  case rest {
    [] -> [head]
    [knot, ..tail] -> {
      let dx = head.0 - knot.0
      let dy = head.1 - knot.1
      let knot = case int.absolute_value(dx) > 1 || int.absolute_value(dy) > 1 {
        True -> #(knot.0 + u.sign(dx), knot.1 + u.sign(dy))
        False -> knot
      }
      [head, ..follow(knot, tail)]
    }
  }
}

fn steps(
  n: Int,
  delta: #(Int, Int),
  rope: List(#(Int, Int)),
  seen: dict.Dict(#(Int, Int), Nil),
) {
  case n {
    0 -> #(rope, seen)
    _ -> {
      let assert [head, ..tail] = rope
      let rope = follow(#(head.0 + delta.0, head.1 + delta.1), tail)
      steps(
        n - 1,
        delta,
        rope,
        dict.insert(seen, u.at(rope, list.length(rope) - 1), Nil),
      )
    }
  }
}

pub fn solve(s: String, part: Int) -> String {
  let length = case part {
    1 -> 2
    _ -> 10
  }
  let #(_, seen) =
    list.fold(
      u.lines(s),
      #(list.repeat(#(0, 0), length), dict.from_list([#(#(0, 0), Nil)])),
      fn(state, line) {
        let assert [d, n] = string.split(line, " ")
        let delta = case d {
          "U" -> #(0, 1)
          "D" -> #(0, -1)
          "L" -> #(-1, 0)
          "R" -> #(1, 0)
          _ -> panic as "Invalid direction"
        }
        steps(u.number(n), delta, state.0, state.1)
      },
    )
  dict.size(seen) |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("R 4", part)
    == case part {
      1 -> "4"
      _ -> "1"
    }
  let assert "36" = solve("R 5\nU 8\nL 8\nD 3\nR 17\nD 10\nL 25\nU 20", 2)
  Nil
}
