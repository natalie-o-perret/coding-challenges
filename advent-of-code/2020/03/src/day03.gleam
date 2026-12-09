import gleam/list
import gleam/string

fn trees(rows: List(List(String)), width: Int, dx: Int, dy: Int) -> Int {
  rows
  |> list.index_map(fn(row, y) {
    case y > 0 && y % dy == 0 {
      False -> 0
      True -> {
        let assert Ok(c) = list.first(list.drop(row, { y / dy * dx } % width))
        case c {
          "#" -> 1
          _ -> 0
        }
      }
    }
  })
  |> list.fold(0, fn(a, b) { a + b })
}

pub fn solve(text: String, part: Int) -> Int {
  let rows =
    text
    |> string.trim_end
    |> string.split("\n")
    |> list.map(fn(r) { string.to_graphemes(string.trim_end(r)) })
  let assert [first, ..] = rows
  let width = list.length(first)
  let assert True =
    width > 0
    && list.all(rows, fn(r) {
      list.length(r) == width && list.all(r, fn(c) { c == "." || c == "#" })
    })
  case part {
    1 -> trees(rows, width, 3, 1)
    _ ->
      list.fold([#(1, 1), #(3, 1), #(5, 1), #(7, 1), #(1, 2)], 1, fn(p, slope) {
        p * trees(rows, width, slope.0, slope.1)
      })
  }
}
