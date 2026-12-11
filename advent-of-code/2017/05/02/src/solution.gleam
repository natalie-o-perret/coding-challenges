import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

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

fn get(d: Dict(k, v), key: k) -> v {
  let assert Ok(v) = dict.get(d, key)
  v
}

fn jump(
  jumps: Dict(Int, Int),
  length: Int,
  position: Int,
  steps: Int,
  part: Int,
) -> Int {
  case position < 0 || position >= length {
    True -> steps
    False -> {
      let offset = get(jumps, position)
      let change = case part == 2 && offset >= 3 {
        True -> -1
        False -> 1
      }
      jump(
        dict.insert(jumps, position, offset + change),
        length,
        position + offset,
        steps + 1,
        part,
      )
    }
  }
}

fn solve(source: String, part: Int) -> String {
  let values = words(source) |> list.map(number)
  let jumps = list.index_map(values, fn(v, i) { #(i, v) }) |> dict.from_list
  jump(jumps, list.length(values), 0, 0, part) |> int.to_string
}

pub fn main() {
  let assert "1" = solve("-1", 2)

  let assert "10" = solve("0\n3\n0\n1\n-3", 2)
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
