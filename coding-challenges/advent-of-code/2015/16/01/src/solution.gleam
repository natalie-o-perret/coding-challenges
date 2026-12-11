import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

fn properties(
  fields: List(String),
  ranged: Bool,
  seen: List(String),
  valid: Bool,
) -> Result(Bool, Nil) {
  case fields {
    [] -> Ok(valid)
    [field, ..rest] -> {
      use #(key, number) <- result.try(string.split_once(field, ": "))
      use value <- result.try(int.parse(number))
      use expected <- result.try(case key {
        "children" | "pomeranians" | "trees" -> Ok(3)
        "cats" -> Ok(7)
        "samoyeds" | "cars" -> Ok(2)
        "akitas" | "vizslas" -> Ok(0)
        "goldfish" -> Ok(5)
        "perfumes" -> Ok(1)
        _ -> Error(Nil)
      })
      case value < 0 || list.contains(seen, key) {
        True -> Error(Nil)
        False -> {
          let matches = case ranged, key {
            True, "cats" | True, "trees" -> value > expected
            True, "pomeranians" | True, "goldfish" -> value < expected
            _, _ -> value == expected
          }
          properties(rest, ranged, [key, ..seen], valid && matches)
        }
      }
    }
  }
}

fn candidates(
  lines: List(String),
  ranged: Bool,
  matches: List(Int),
) -> Result(Int, Nil) {
  case lines {
    [] ->
      case matches {
        [id] -> Ok(id)
        _ -> Error(Nil)
      }
    [raw, ..rest] -> {
      let line = string.trim(raw)
      case line {
        "" -> candidates(rest, ranged, matches)
        _ -> {
          use #(header, fields) <- result.try(string.split_once(line, ": "))
          case string.split(header, " ") {
            ["Sue", number] -> {
              use id <- result.try(int.parse(number))
              use valid <- result.try(properties(
                string.split(fields, ", "),
                ranged,
                [],
                True,
              ))
              case id >= 0, valid {
                False, _ -> Error(Nil)
                True, True -> candidates(rest, ranged, [id, ..matches])
                True, False -> candidates(rest, ranged, matches)
              }
            }
            _ -> Error(Nil)
          }
        }
      }
    }
  }
}

fn solve(source: String, ranged: Bool) -> Result(Int, Nil) {
  candidates(string.split(source, "\n"), ranged, [])
}

pub fn main() {
  let sample =
    "Sue 1: cats: 7, trees: 3, pomeranians: 3\nSue 2: cats: 8, trees: 4, pomeranians: 2"
  let assert Ok(1) = solve(sample, False)
  let assert Ok(2) = solve(sample, True)
  let assert Ok(9) = solve("Sue 9: cars: 2", False)
  let assert Error(Nil) = solve("Sue 1: unknown: 0", False)
  let assert Error(Nil) = solve("Sue 1: cats: 0", False)
  let assert Error(Nil) = solve("Sue 1: cars: 2\nSue 2: cars: 2", False)
  let assert Error(Nil) = solve("", False)
  let assert Ok(answer) = solve(aoc.read_input(), False)
    as "Expected one valid matching Sue"
  io.println("Gleam: " <> int.to_string(answer))
}
