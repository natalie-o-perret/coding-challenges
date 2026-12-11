import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn is_nice(text: String) -> Bool {
  let characters = string.to_graphemes(text)
  has_repeated_pair(characters, dict.new(), 0) && has_sandwich(characters)
}

fn has_repeated_pair(
  characters: List(String),
  seen: Dict(#(String, String), Int),
  position: Int,
) -> Bool {
  case characters {
    [first, second, ..rest] -> {
      let pair = #(first, second)
      case dict.get(seen, pair) {
        Ok(previous) if position - previous >= 2 -> True
        Ok(_) -> has_repeated_pair([second, ..rest], seen, position + 1)
        Error(_) ->
          has_repeated_pair(
            [second, ..rest],
            dict.insert(seen, pair, position),
            position + 1,
          )
      }
    }
    _ -> False
  }
}

fn has_sandwich(characters: List(String)) -> Bool {
  case characters {
    [first, second, third, ..rest] ->
      first == third || has_sandwich([second, third, ..rest])
    _ -> False
  }
}

fn count_nice_strings(source: String) -> Int {
  source
  |> string.split("\n")
  |> list.map(string.trim)
  |> list.count(is_nice)
}

pub fn main() {
  let assert True = is_nice("qjhvhtzxzqqjkmpb")
  let assert True = is_nice("xxyxx")
  let assert False = is_nice("uurcxstgmygtbstg")
  let assert False = is_nice("ieodomkazucvgmuy")
  let assert False = is_nice("aaa")
  let assert True = is_nice("aaaa")
  let assert True = is_nice("xyxy")
  let assert False = is_nice("")
  let assert False = is_nice("xyx")
  let assert 1 = count_nice_strings("xxyxx\r\n\naaa\n")

  io.println("Gleam: " <> int.to_string(count_nice_strings(aoc.read_input())))
}
