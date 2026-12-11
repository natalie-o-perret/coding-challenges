import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn require(condition: Bool) {
  let assert True = condition
  Nil
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  n
}

fn words(s: String) -> List(String) {
  s
  |> string.replace("\t", " ")
  |> string.replace("\r", " ")
  |> string.replace("\n", " ")
  |> string.split(" ")
  |> list.filter(fn(w) { w != "" })
}

fn redistribute(banks: List(Int), index: Int) -> List(Int) {
  let blocks = get_at(banks, index)
  let n = list.length(banks)
  list.index_map(banks, fn(value, i) {
    let base = case i == index {
      True -> 0
      False -> value
    }
    let distance = { i - index + n } % n
    base
    + blocks
    / n
    + case distance > 0 && distance <= blocks % n {
      True -> 1
      False -> 0
    }
  })
}

fn reallocate(
  banks: List(Int),
  seen: Dict(List(Int), Int),
  steps: Int,
  part: Int,
) -> Int {
  case dict.get(seen, banks) {
    Ok(first) ->
      case part {
        1 -> steps
        _ -> steps - first
      }
    Error(_) -> {
      let assert [first, ..rest] = banks
      let largest = list.fold(rest, first, int.max)
      let assert Ok(index) =
        list.find_map(list.index_map(banks, fn(v, i) { #(v, i) }), fn(pair) {
          case pair.0 == largest {
            True -> Ok(pair.1)
            False -> Error(Nil)
          }
        })
      reallocate(
        redistribute(banks, index),
        dict.insert(seen, banks, steps),
        steps + 1,
        part,
      )
    }
  }
}

fn get_at(xs: List(Int), i: Int) -> Int {
  let assert [v, ..] = list.drop(xs, i)
  v
}

fn solve(source: String, part: Int) -> String {
  let banks = words(source) |> list.map(number)
  require(!list.is_empty(banks) && list.all(banks, fn(v) { v >= 0 }))
  reallocate(banks, dict.new(), 0, part) |> int.to_string
}

pub fn main() {
  let assert "1" = solve("0", 2)
  let assert "2" = solve("1 1", 2)

  let assert "4" = solve("0 2 7 0", 2)
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
