import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string

fn bfs(frontier, distances, cells, depth) {
  case frontier {
    [] -> distances
    _ -> {
      let #(next, distances) =
        list.fold(frontier, #([], distances), fn(acc, p) {
          let #(x, y) = p
          list.fold(
            [#(x + 1, y), #(x - 1, y), #(x, y + 1), #(x, y - 1)],
            acc,
            fn(acc, p) {
              let #(next, d) = acc
              case dict.has_key(cells, p) && !dict.has_key(d, p) {
                True -> #([p, ..next], dict.insert(d, p, depth + 1))
                False -> acc
              }
            },
          )
        })
      bfs(next, distances, cells, depth + 1)
    }
  }
}

pub fn solve(text: String, radius: Int, saving: Int) -> Int {
  let rows = string.split(string.trim(string.replace(text, "\r", "")), "\n")
  let assert [first, ..] = rows
  let assert True =
    list.all(rows, fn(r) { string.length(r) == string.length(first) })
  let cells =
    rows
    |> list.index_map(fn(row, y) {
      row
      |> string.to_graphemes
      |> list.index_map(fn(c, x) {
        let assert True = list.contains(["#", ".", "S", "E"], c)
        #(#(x, y), c)
      })
    })
    |> list.flatten
    |> list.filter(fn(p) { p.1 != "#" })
    |> dict.from_list
  let assert [#(start, _)] =
    dict.to_list(cells) |> list.filter(fn(p) { p.1 == "S" })
  let assert [#(end, _)] =
    dict.to_list(cells) |> list.filter(fn(p) { p.1 == "E" })
  let ds = bfs([start], dict.from_list([#(start, 0)]), cells, 0)
  let de = bfs([end], dict.from_list([#(end, 0)]), cells, 0)
  let assert Ok(baseline) = dict.get(ds, end)
  ds
  |> dict.to_list
  |> list.fold(0, fn(count, p) {
    let #(#(x, y), d) = p
    let n =
      int.range(-radius, radius + 1, 0, fn(count, dx) {
        int.range(
          -radius + int.absolute_value(dx),
          radius - int.absolute_value(dx) + 1,
          count,
          fn(count, dy) {
            let qualifies = case dict.get(de, #(x + dx, y + dy)) {
              Error(_) -> False
              Ok(e) ->
                { dx != 0 || dy != 0 }
                && baseline
                - d
                - int.absolute_value(dx)
                - int.absolute_value(dy)
                - e
                >= saving
            }
            count
            + case qualifies {
              True -> 1
              False -> 0
            }
          },
        )
      })
    count + n
  })
}
