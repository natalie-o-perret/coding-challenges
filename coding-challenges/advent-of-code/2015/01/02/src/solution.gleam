import aoc
import gleam/int
import gleam/io
import gleam/string

fn find_basement_position(source: String) -> Int {
  find_basement(string.to_graphemes(source), 0, 1)
}

fn find_basement(characters: List(String), floor: Int, position: Int) -> Int {
  case characters {
    [] -> 0
    [character, ..rest] -> {
      let next_floor = case character {
        "(" -> floor + 1
        ")" -> floor - 1
        _ -> floor
      }
      case next_floor {
        -1 -> position
        _ -> find_basement(rest, next_floor, position + 1)
      }
    }
  }
}

pub fn main() {
  let assert 1 = find_basement_position(")")
  let assert 5 = find_basement_position("()())")
  let assert 0 = find_basement_position("(())")
  let assert 0 = find_basement_position("")

  io.println(
    "Gleam: " <> int.to_string(find_basement_position(aoc.read_input())),
  )
}
