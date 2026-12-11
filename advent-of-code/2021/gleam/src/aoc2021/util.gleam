import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

pub type Point =
  #(Int, Int)

@external(erlang, "aoc2021_ffi", "matches")
pub fn matches(text: String, pattern: String) -> Bool

@external(erlang, "aoc2021_ffi", "tokens")
pub fn tokens(text: String, pattern: String) -> List(String)

pub fn number(text: String) -> Int {
  let assert True = matches(text, "-?[0-9]+")
  let assert Ok(n) = int.parse(text)
  n
}

pub fn ints(text: String) -> List(Int) {
  tokens(text, "[^0-9-]+")
  |> list.filter(fn(token) { token != "-" })
  |> list.map(number)
}

pub fn normalise(text: String) -> String {
  text |> string.replace("\r\n", "\n") |> string.replace("\r", "\n")
}

pub fn lines(text: String) -> List(String) {
  text |> normalise |> string.trim |> string.split("\n")
}

pub fn blocks(text: String) -> List(String) {
  text |> normalise |> string.trim |> tokens("\n[ \t]*\n")
}

pub fn range(low: Int, high: Int) -> List(Int) {
  case low > high {
    True -> []
    False -> int.range(high, low - 1, [], fn(xs, n) { [n, ..xs] })
  }
}

pub fn at(xs: List(a), index: Int) -> a {
  let assert [x, ..rest] = xs
  case index {
    0 -> x
    _ -> at(rest, index - 1)
  }
}

pub fn put(xs: List(a), index: Int, value: a) -> List(a) {
  let assert [x, ..rest] = xs
  case index {
    0 -> [value, ..rest]
    _ -> [x, ..put(rest, index - 1, value)]
  }
}

pub fn get(map: Dict(k, v), key: k, default: v) -> v {
  case dict.get(map, key) {
    Ok(value) -> value
    Error(_) -> default
  }
}

pub fn add(map: Dict(k, Int), key: k, n: Int) -> Dict(k, Int) {
  dict.insert(map, key, get(map, key, 0) + n)
}

pub fn frequencies(xs: List(a)) -> Dict(a, Int) {
  list.fold(xs, dict.new(), fn(map, x) { add(map, x, 1) })
}

pub fn set(xs: List(a)) -> Dict(a, Nil) {
  list.fold(xs, dict.new(), fn(map, x) { dict.insert(map, x, Nil) })
}

pub fn sign(n: Int) -> Int {
  case n {
    0 -> 0
    n if n > 0 -> 1
    _ -> -1
  }
}

pub fn floor_div(a: Int, b: Int) -> Int {
  let q = a / b
  case a % b < 0 {
    True -> q - 1
    False -> q
  }
}

pub fn ceil_div(a: Int, b: Int) -> Int {
  -floor_div(-a, b)
}

pub fn neighbours(p: Point) -> List(Point) {
  [#(p.0 + 1, p.1), #(p.0 - 1, p.1), #(p.0, p.1 + 1), #(p.0, p.1 - 1)]
}

pub fn around(p: Point) -> List(Point) {
  list.flat_map(range(-1, 1), fn(dy) {
    list.map(range(-1, 1), fn(dx) { #(p.0 + dx, p.1 + dy) })
  })
}

pub fn grid(text: String, allowed: String) -> #(Int, Int, Dict(Point, String)) {
  let rows = lines(text) |> list.map(string.to_graphemes)
  let width = list.length(at(rows, 0))
  let assert True =
    width > 0 && list.all(rows, fn(r) { list.length(r) == width })
  let valid = string.to_graphemes(allowed)
  let assert True =
    list.all(list.flatten(rows), fn(c) { list.contains(valid, c) })
  let cells =
    list.index_map(rows, fn(row, y) {
      list.index_map(row, fn(c, x) { #(#(x, y), c) })
    })
    |> list.flatten
    |> dict.from_list
  #(width, list.length(rows), cells)
}

pub fn digit_grid(
  text: String,
  allowed: String,
) -> #(Int, Int, Dict(Point, Int)) {
  let #(w, h, cells) = grid(text, allowed)
  #(w, h, dict.map_values(cells, fn(_, c) { number(c) }))
}

pub type Heap(a) {
  Empty
  Node(Int, a, Heap(a), Heap(a))
}

fn merge(a: Heap(a), b: Heap(a)) -> Heap(a) {
  case a, b {
    Empty, _ -> b
    _, Empty -> a
    Node(pa, va, la, ra), Node(pb, _, _, _) if pa <= pb ->
      Node(pa, va, merge(ra, b), la)
    _, Node(pb, vb, lb, rb) -> Node(pb, vb, merge(rb, a), lb)
  }
}

pub fn push(heap: Heap(a), priority: Int, value: a) -> Heap(a) {
  merge(heap, Node(priority, value, Empty, Empty))
}

pub fn pop(heap: Heap(a)) -> Result(#(Int, a, Heap(a)), Nil) {
  case heap {
    Empty -> Error(Nil)
    Node(p, v, left, right) -> Ok(#(p, v, merge(left, right)))
  }
}

pub fn dijkstra(
  start: a,
  goal: fn(a) -> Bool,
  moves: fn(a) -> List(#(a, Int)),
) -> Int {
  search(push(Empty, 0, start), dict.from_list([#(start, 0)]), goal, moves)
}

fn search(
  heap: Heap(a),
  distances: Dict(a, Int),
  goal: fn(a) -> Bool,
  moves: fn(a) -> List(#(a, Int)),
) -> Int {
  let assert Ok(#(cost, state, heap)) = pop(heap)
  case cost != get(distances, state, -1), goal(state) {
    True, _ -> search(heap, distances, goal, moves)
    False, True -> cost
    False, False -> {
      let #(heap, distances) =
        list.fold(moves(state), #(heap, distances), fn(acc, move) {
          let #(next, weight) = move
          let candidate = cost + weight
          let old = get(acc.1, next, -1)
          case old < 0 || candidate < old {
            True -> #(
              push(acc.0, candidate, next),
              dict.insert(acc.1, next, candidate),
            )
            False -> acc
          }
        })
      search(heap, distances, goal, moves)
    }
  }
}
