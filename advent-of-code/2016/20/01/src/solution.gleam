import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

fn solve(source: String, maximum: Int) -> #(Option(Int), Int) {
  let ranges =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
    |> list.map(fn(s) {
      let assert [a, b] = string.split(s, "-")
      let assert Ok(a) = int.parse(a)
      let assert Ok(b) = int.parse(b)
      let assert True = a >= 0 && a <= b && b <= maximum
      #(a, b)
    })
  let sorted =
    list.sort([#(maximum + 1, maximum + 1), ..ranges], fn(a, b) {
      int.compare(a.0, b.0)
    })
  let state =
    list.fold(sorted, #(0, 0, None), fn(state, r) {
      let #(cursor, count, first) = state
      let first = case first, r.0 > cursor {
        None, True -> Some(cursor)
        _, _ -> first
      }
      #(int.max(cursor, r.1 + 1), count + int.max(0, r.0 - cursor), first)
    })
  #(state.2, state.1)
}

pub fn main() {
  let assert #(Some(3), 2) = solve("5-8\n0-2\n4-7", 9)
  let assert #(None, 0) = solve("0-4294967295", 4_294_967_295)
  let assert Some(first) = solve(aoc.read_input(), 4_294_967_295).0
  io.println("Gleam: " <> int.to_string(first))
}
