import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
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
  let #(_, total) =
    list.fold(
      list.drop(rows, y + 1),
      #(dict.from_list([#(x, True)]), 0),
      fn(state, row) {
        row
        |> list.index_map(fn(c, col) { #(c, col) })
        |> list.fold(#(dict.new(), state.1), fn(next, cell) {
          case dict.has_key(state.0, cell.1) {
            False -> next
            True ->
              case cell.0 {
                "^" -> {
                  let following =
                    list.fold([cell.1 - 1, cell.1 + 1], next.0, fn(beams, col) {
                      case col >= 0 && col < width {
                        True -> dict.insert(beams, col, True)
                        False -> beams
                      }
                    })
                  #(following, next.1 + 1)
                }
                _ -> #(dict.insert(next.0, cell.1, True), next.1)
              }
          }
        })
      },
    )
  total
}

pub fn main() {
  let assert 4 = solve("..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n")
  let assert 1 = solve("S\n^\n^\n")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
