import aoc
import gleam/dict
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

fn signatures(
  identifier: String,
  characters: List(String),
  position: Int,
  seen: dict.Dict(#(Int, String), String),
) -> #(dict.Dict(#(Int, String), String), Option(String)) {
  case characters {
    [] -> #(seen, None)
    [character, ..rest] -> {
      let common =
        string.slice(identifier, 0, position)
        <> string.slice(identifier, position + 1, string.length(identifier))
      let key = #(position, common)
      case dict.get(seen, key) {
        Ok(old) if old != character -> #(seen, Some(common))
        _ ->
          signatures(
            identifier,
            rest,
            position + 1,
            dict.insert(seen, key, character),
          )
      }
    }
  }
}

fn find(ids: List(String), seen: dict.Dict(#(Int, String), String)) -> String {
  let assert [identifier, ..rest] = ids
  let assert True =
    list.all(string.to_utf_codepoints(identifier), fn(cp) {
      let c = string.utf_codepoint_to_int(cp)
      c >= 97 && c <= 122
    })
  let #(seen, answer) =
    signatures(identifier, string.to_graphemes(identifier), 0, seen)
  case answer {
    Some(common) -> common
    None -> find(rest, seen)
  }
}

pub fn solve(source: String) -> String {
  let ids =
    source
    |> string.replace("\n", " ")
    |> string.replace("\r", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(s) { s != "" })
  let assert True =
    list.all(ids, fn(identifier) {
      list.all(string.to_utf_codepoints(identifier), fn(cp) {
        let c = string.utf_codepoint_to_int(cp)
        c >= 97 && c <= 122
      })
    })
  find(ids, dict.new())
}

pub fn main() {
  let assert "fgij" = solve("abcde fghij klmno pqrst fguij axcye wvxyz")
  let assert "ac" = solve("abc abc axc")
  let assert "fgij" = solve("ab ba abc fghij fguij")
  io.println("Gleam: " <> solve(aoc.read_input()))
}
