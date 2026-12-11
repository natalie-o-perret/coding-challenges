import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/string

type Edge {
  Edge(distance: Int, i: Int, j: Int)
}

fn coordinate(s: String) -> Int {
  let digits = case string.starts_with(s, "-") {
    True -> string.drop_start(s, 1)
    False -> s
  }
  let assert True =
    digits != ""
    && list.all(string.to_graphemes(digits), fn(c) {
      list.contains(["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"], c)
    })
  let assert Ok(n) = int.parse(s)
  let assert True = n >= -1_000_000_000 && n <= 1_000_000_000
  n
}

fn root(parents: Dict(Int, Int), i: Int) -> Int {
  case dict.get(parents, i) {
    Error(_) -> i
    Ok(parent) -> root(parents, parent)
  }
}

fn solve(source: String, count: Int) -> Int {
  let points =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim_end
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert [x, y, z] = string.split(line, ",")
      #(coordinate(x), coordinate(y), coordinate(z))
    })
  let n = list.length(points)
  // shortcut: quadratic edge storage, replace all-pairs sorting above 3000 boxes
  let assert True = n >= 2 && n <= 3000
  let indexed = list.index_map(points, fn(p, i) { #(i, p) })
  let edges =
    list.flat_map(indexed, fn(a) {
      indexed
      |> list.filter(fn(b) { b.0 > a.0 })
      |> list.map(fn(b) {
        let dx = a.1.0 - b.1.0
        let dy = a.1.1 - b.1.1
        let dz = a.1.2 - b.1.2
        Edge(dx * dx + dy * dy + dz * dz, a.0, b.0)
      })
    })
    |> list.sort(fn(a, b) {
      case int.compare(a.distance, b.distance) {
        order.Eq ->
          case int.compare(a.i, b.i) {
            order.Eq -> int.compare(a.j, b.j)
            other -> other
          }
        other -> other
      }
    })
  let assert True = count >= 0 && count <= list.length(edges)
  let sizes = indexed |> list.map(fn(p) { #(p.0, 1) }) |> dict.from_list
  let #(_, sizes) =
    list.fold(list.take(edges, count), #(dict.new(), sizes), fn(state, edge) {
      let a = root(state.0, edge.i)
      let b = root(state.0, edge.j)
      case a == b {
        True -> state
        False -> {
          let assert Ok(sa) = dict.get(state.1, a)
          let assert Ok(sb) = dict.get(state.1, b)
          let #(a, b) = case sa < sb {
            True -> #(b, a)
            False -> #(a, b)
          }
          #(
            dict.insert(state.0, b, a),
            state.1 |> dict.delete(b) |> dict.insert(a, sa + sb),
          )
        }
      }
    })
  sizes
  |> dict.values
  |> list.sort(fn(a, b) { int.compare(b, a) })
  |> list.take(3)
  |> list.fold(1, fn(a, b) { a * b })
}

pub fn main() {
  let assert 4 = solve("1,0,0\n4,100,100\n8,0,0\n12,100,100\n", 2)
  let assert 4 = solve("-999999998,0,0\n1,0,0\n1000000000,0,0\n1,1,0\n", 3)
  let assert 3 = solve("1,0,0\n2,0,0\n4,0,0\n8,0,0\n", 3)
  let assert 3 = solve("1,0,0\n3,0,0\n5,0,0\n7,0,0\n", 2)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), 1000)))
}
