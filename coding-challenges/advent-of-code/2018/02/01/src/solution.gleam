import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string

pub fn solve(source: String) -> Int {
  let ids =
    source
    |> string.replace("\n", " ")
    |> string.replace("\r", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(s) { s != "" })
  let #(twos, threes) =
    list.fold(ids, #(0, 0), fn(acc, identifier) {
      let assert True =
        list.all(string.to_utf_codepoints(identifier), fn(cp) {
          let c = string.utf_codepoint_to_int(cp)
          c >= 97 && c <= 122
        })
      let counts =
        identifier
        |> string.to_graphemes
        |> list.fold(dict.new(), fn(counts, c) {
          let count = case dict.get(counts, c) {
            Ok(n) -> n
            Error(_) -> 0
          }
          dict.insert(counts, c, count + 1)
        })
        |> dict.values
      let two = case list.contains(counts, 2) {
        True -> 1
        False -> 0
      }
      let three = case list.contains(counts, 3) {
        True -> 1
        False -> 0
      }
      #(acc.0 + two, acc.1 + three)
    })
  twos * threes
}

pub fn main() {
  let assert 12 = solve("abcdef bababc abbcde abcccd aabcdd abcdee ababab")
  let assert 0 = solve("aaaa")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
