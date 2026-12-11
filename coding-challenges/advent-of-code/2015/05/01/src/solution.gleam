import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn is_nice(text: String) -> Bool {
  let characters = string.to_graphemes(text)
  list.count(characters, fn(character) {
    list.contains(["a", "e", "i", "o", "u"], character)
  })
  >= 3
  && has_double(characters)
  && !list.any(["ab", "cd", "pq", "xy"], fn(pair) {
    string.contains(text, pair)
  })
}

fn has_double(characters: List(String)) -> Bool {
  case characters {
    [first, second, ..rest] -> first == second || has_double([second, ..rest])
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
  let assert True = is_nice("ugknbfddgicrmopn")
  let assert True = is_nice("aaa")
  let assert False = is_nice("jchzalrnumimnmhp")
  let assert False = is_nice("haegwjzuvuyypxyu")
  let assert False = is_nice("dvszwmarrgswjxmb")
  let assert False = is_nice("")
  let assert False = is_nice("aei")
  let assert False = is_nice("aab")
  let assert 1 = count_nice_strings("aaa\r\n\njchzalrnumimnmhp\n")

  io.println("Gleam: " <> int.to_string(count_nice_strings(aoc.read_input())))
}
