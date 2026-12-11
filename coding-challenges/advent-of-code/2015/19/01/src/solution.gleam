import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set
import gleam/string

fn molecule(text: String) -> Result(String, Nil) {
  let valid =
    text != ""
    && list.all(string.to_utf_codepoints(text), fn(cp) {
      let c = string.utf_codepoint_to_int(cp)
      { c >= 48 && c <= 57 }
      || { c >= 65 && c <= 90 }
      || { c >= 97 && c <= 122 }
    })
  case valid {
    True -> Ok(text)
    False -> Error(Nil)
  }
}

fn parse(text: String) -> Result(#(List(#(String, String)), String), Nil) {
  case
    text |> string.trim |> string.replace("\r\n", "\n") |> string.split("\n\n")
  {
    [rules, target] -> {
      use target <- result.try(molecule(target))
      use rules <- result.try(
        list.try_map(string.split(rules, "\n"), fn(line) {
          case string.split(line, " => ") {
            [left, right] -> {
              use left <- result.try(molecule(left))
              use right <- result.try(molecule(right))
              Ok(#(left, right))
            }
            _ -> Error(Nil)
          }
        }),
      )
      Ok(#(rules, target))
    }
    _ -> Error(Nil)
  }
}

fn solve(text: String) -> Int {
  let assert Ok(#(rules, target)) = parse(text) as "Invalid replacement input"
  rules
  |> list.fold(set.new(), fn(found, rule) {
    let #(left, right) = rule
    int.range(0, string.length(target), found, fn(found, i) {
      case string.starts_with(string.drop_start(target, i), left) {
        True ->
          set.insert(
            found,
            string.slice(target, 0, i)
              <> right
              <> string.drop_start(target, i + string.length(left)),
          )
        False -> found
      }
    })
  })
  |> set.size
}

pub fn main() {
  let sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n"
  let assert 4 = solve(sample <> "HOH")
  let assert 7 = solve(sample <> "HOHOHO")
  let assert 1 = solve("H => OO\n\nH2O")
  let assert 2 = solve("e => He\nH => HO\n\nHOe")
  let assert 2 = solve("H => O\n\nHeH")
  let assert 2 = solve("AA => B\n\nAAA")
  let assert 1 = solve("H => H\nH => H\n\nHH")
  list.each(
    ["H => HO\nHOH", "H => H!\n\nH", "H => O\n\nH\nO", " => O\n\nH"],
    fn(text) {
      let assert Error(_) = parse(text)
    },
  )
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
