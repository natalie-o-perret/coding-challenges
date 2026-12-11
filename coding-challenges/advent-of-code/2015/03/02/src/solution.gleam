import aoc
import gleam/int
import gleam/io
import gleam/set.{type Set}
import gleam/string

fn count_houses_with_robo(directions: String) -> Int {
  visit_houses(
    string.to_graphemes(string.trim(directions)),
    #(0, 0),
    #(0, 0),
    set.from_list([#(0, 0)]),
  )
}

fn visit_houses(
  directions: List(String),
  current: #(Int, Int),
  other: #(Int, Int),
  visited: Set(#(Int, Int)),
) -> Int {
  case directions {
    [] -> set.size(visited)
    [direction, ..rest] -> {
      let #(x, y) = current
      let next = case direction {
        "^" -> #(x, y + 1)
        "v" -> #(x, y - 1)
        ">" -> #(x + 1, y)
        "<" -> #(x - 1, y)
        _ -> panic as "Unknown direction"
      }
      visit_houses(rest, other, next, set.insert(visited, next))
    }
  }
}

pub fn main() {
  let assert 3 = count_houses_with_robo("^v")
  let assert 3 = count_houses_with_robo("^>v<")
  let assert 11 = count_houses_with_robo("^v^v^v^v^v")
  let assert 1 = count_houses_with_robo("")
  let assert 2 = count_houses_with_robo(">")

  io.println(
    "Gleam: " <> int.to_string(count_houses_with_robo(aoc.read_input())),
  )
}
