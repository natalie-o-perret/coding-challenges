import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

fn solve(source: String) -> Int {
  let rows =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim_end
    |> string.split("\n")
    |> list.map(string.to_graphemes)
  let assert [first, ..] = rows
  let width = list.length(first)
  let assert True =
    width > 0
    && list.all(rows, fn(row) {
      list.length(row) == width
      && list.all(row, fn(c) { list.contains([".", "^", "S"], c) })
    })
  let starts =
    rows
    |> list.index_map(fn(row, y) {
      row
      |> list.index_map(fn(c, x) { #(c, y, x) })
      |> list.filter(fn(p) { p.0 == "S" })
    })
    |> list.flatten
  let assert [#(_, y, x)] = starts
  let #(beams, escaped) =
    list.fold(
      list.drop(rows, y + 1),
      #(dict.from_list([#(x, 1)]), 0),
      fn(state, row) {
        row
        |> list.index_map(fn(c, col) { #(c, col) })
        |> list.fold(#(dict.new(), state.1), fn(next, cell) {
          let count = dict.get(state.0, cell.1) |> result.unwrap(0)
          let destinations = case cell.0 {
            "^" -> [cell.1 - 1, cell.1 + 1]
            _ -> [cell.1]
          }
          list.fold(destinations, next, fn(next, col) {
            case col >= 0 && col < width {
              True -> {
                let previous = dict.get(next.0, col) |> result.unwrap(0)
                #(dict.insert(next.0, col, previous + count), next.1)
              }
              False -> #(next.0, next.1 + count)
            }
          })
        })
      },
    )
  escaped + int.sum(dict.values(beams))
}

pub fn main() {
  let assert 6 = solve("..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n")
  let assert 2 = solve("S\n^\n^\n")
  let assert 2 = solve("S.\n^.\n")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
