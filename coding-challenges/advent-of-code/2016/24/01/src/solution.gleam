import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

type Point =
  #(Int, Int)

fn parse(text: String) -> #(Dict(Point, Nil), List(Point)) {
  let rows = text |> string.trim_end |> string.split("\n")
  let assert [first, ..] = rows
  let width = string.length(first)
  let assert True = width > 0
  let cells =
    list.index_map(rows, fn(raw, y) {
      let row = string.trim_end(raw)
      let assert True = string.length(row) == width
        as "Expected a rectangular maze"
      list.index_map(string.to_graphemes(row), fn(cell, x) { #(cell, #(x, y)) })
    })
    |> list.flatten
  let #(open, points) =
    list.fold(cells, #(dict.new(), dict.new()), fn(acc, cell) {
      let #(open, points) = acc
      let #(cell, p) = cell
      case cell {
        "#" -> acc
        "." -> #(dict.insert(open, p, Nil), points)
        _ -> {
          let assert Ok(label) = int.parse(cell) as "Invalid maze cell"
          let assert True = label >= 0 && label <= 9
          let assert False = dict.has_key(points, label)
            as "Duplicate numbered location"
          #(dict.insert(open, p, Nil), dict.insert(points, label, p))
        }
      }
    })
  let assert True = dict.has_key(points, 0) as "Missing start"
  let locations =
    points
    |> dict.keys
    |> list.sort(int.compare)
    |> list.map(fn(label) {
      let assert Ok(p) = dict.get(points, label)
      p
    })
  #(open, locations)
}

fn bfs(
  open: Dict(Point, Nil),
  front: List(Point),
  back: List(Point),
  distances: Dict(Point, Int),
) -> Dict(Point, Int) {
  case front, back {
    [], [] -> distances
    [], _ -> bfs(open, list.reverse(back), [], distances)
    [#(x, y) as p, ..rest], _ -> {
      let assert Ok(distance) = dict.get(distances, p)
      let #(back, distances) =
        list.fold(
          [#(x - 1, y), #(x + 1, y), #(x, y - 1), #(x, y + 1)],
          #(back, distances),
          fn(acc, next) {
            let #(back, distances) = acc
            case dict.has_key(open, next) && !dict.has_key(distances, next) {
              True -> #(
                [next, ..back],
                dict.insert(distances, next, distance + 1),
              )
              False -> acc
            }
          },
        )
      bfs(open, rest, back, distances)
    }
  }
}

fn shortest_route(text: String, return_home: Bool) -> Int {
  let #(open, locations) = parse(text)
  let n = list.length(locations)
  let distances =
    locations
    |> list.index_map(fn(start, i) {
      let visited = bfs(open, [start], [], dict.from_list([#(start, 0)]))
      list.index_map(locations, fn(target, j) {
        let assert Ok(distance) = dict.get(visited, target)
          as "Unreachable numbered location"
        #(#(i, j), distance)
      })
    })
    |> list.flatten
    |> dict.from_list
  let full = int.bitwise_shift_left(1, n)
  let dp =
    int.range(1, full, dict.from_list([#(#(1, 0), 0)]), fn(dp, mask) {
      int.range(0, n, dp, fn(dp, last) {
        case dict.get(dp, #(mask, last)) {
          Error(_) -> dp
          Ok(cost) ->
            int.range(0, n, dp, fn(dp, target) {
              let bit = int.bitwise_shift_left(1, target)
              case int.bitwise_and(mask, bit) == 0 {
                False -> dp
                True -> {
                  let assert Ok(distance) = dict.get(distances, #(last, target))
                  let key = #(int.bitwise_or(mask, bit), target)
                  let value = cost + distance
                  case dict.get(dp, key) {
                    Ok(old) if old <= value -> dp
                    _ -> dict.insert(dp, key, value)
                  }
                }
              }
            })
        }
      })
    })
  let costs =
    int.range(0, n, [], fn(costs, last) {
      case dict.get(dp, #(full - 1, last)) {
        Error(_) -> costs
        Ok(cost) -> {
          let assert Ok(back) = dict.get(distances, #(last, 0))
          [
            cost
              + case return_home {
              True -> back
              False -> 0
            },
            ..costs
          ]
        }
      }
    })
  let assert [first, ..rest] = costs
  list.fold(rest, first, fn(a, b) {
    case a < b {
      True -> a
      False -> b
    }
  })
}

pub fn main() {
  let sample = "###########\n#0.1.....2#\n#.#######.#\n#4.......3#\n###########"
  let assert 14 = shortest_route(sample, False)
  let assert 20 = shortest_route(sample, True)
  let assert 2 = shortest_route("0.2", False)
  let assert 0 = shortest_route("0", True)
  io.println(
    "Gleam: " <> int.to_string(shortest_route(aoc.read_input(), False)),
  )
}
