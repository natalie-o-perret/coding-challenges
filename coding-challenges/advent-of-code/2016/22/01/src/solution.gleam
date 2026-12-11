import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

type Node {
  Node(x: Int, y: Int, size: Int, used: Int)
}

type State {
  Slide(hole: Int, goal: Int)
  Full(used: List(Int), goal: Int)
}

fn get(d: Dict(a, b), k: a) -> b {
  let assert Ok(v) = dict.get(d, k)
  v
}

fn at(s: List(Int), i: Int) -> Int {
  let assert Ok(v) = list.first(list.drop(s, i))
  v
}

fn number(s: String, suffix: String) -> Int {
  let assert True = string.ends_with(s, suffix)
  let assert Ok(n) = int.parse(string.drop_end(s, string.length(suffix)))
  let assert True = n >= 0
  n
}

fn parse(source: String) -> List(Node) {
  let nodes =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) {
      s != ""
      && !string.starts_with(s, "root@")
      && !string.starts_with(s, "Filesystem")
    })
    |> list.map(fn(line) {
      let assert [name, size, used, avail, percent] =
        line
        |> string.replace("\t", " ")
        |> string.split(" ")
        |> list.filter(fn(s) { s != "" })
      let assert True = string.starts_with(name, "/dev/grid/node-x")
      let assert [x, y] = string.split(string.drop_start(name, 16), "-y")
      let assert Ok(x) = int.parse(x)
      let assert Ok(y) = int.parse(y)
      let size = number(size, "T")
      let used = number(used, "T")
      let avail = number(avail, "T")
      let percent = number(percent, "%")
      let assert True =
        x >= 0
        && y >= 0
        && size > 0
        && used <= size
        && avail == size - used
        && percent <= 100
      Node(x, y, size, used)
    })
  let coords = list.map(nodes, fn(n) { #(n.x, n.y) })
  let assert True = list.length(list.unique(coords)) == list.length(nodes)
  nodes
}

fn search(
  front: List(#(State, Int)),
  back: List(#(State, Int)),
  seen: Dict(State, Bool),
  target: Int,
  next: fn(State) -> List(State),
) -> Int {
  case front {
    [] -> {
      let assert True = back != [] as "Goal data cannot reach origin"
      search(list.reverse(back), [], seen, target, next)
    }
    [#(s, d), ..rest] -> {
      let g = case s {
        Slide(_, g) | Full(_, g) -> g
      }
      case g == target {
        True -> d
        False -> {
          let #(back, seen) =
            list.fold(next(s), #(back, seen), fn(acc, n) {
              case dict.has_key(acc.1, n) {
                True -> acc
                False -> #([#(n, d + 1), ..acc.0], dict.insert(acc.1, n, True))
              }
            })
          search(rest, back, seen, target, next)
        }
      }
    }
  }
}

fn solve(source: String, transfer: Bool) -> Int {
  let nodes = parse(source)
  let indexed = list.index_map(nodes, fn(n, i) { #(i, n) })
  let table = dict.from_list(indexed)
  let ids = list.map(indexed, fn(p) { p.0 })
  let assert Ok(#(target, _)) =
    list.find(indexed, fn(p) { p.1.x == 0 && p.1.y == 0 })
  case transfer {
    False ->
      list.fold(indexed, 0, fn(count, a) {
        count
        + list.length(
          list.filter(indexed, fn(b) {
            a.0 != b.0 && a.1.used > 0 && a.1.used <= b.1.size - b.1.used
          }),
        )
      })
    True -> {
      let top =
        list.filter(indexed, fn(p) { p.1.y == 0 })
        |> list.sort(fn(a, b) { int.compare(b.1.x, a.1.x) })
      let assert Ok(#(goal, goal_node)) = list.first(top)
      let assert True = goal_node.used > 0
      let adj =
        ids
        |> list.map(fn(a) {
          #(
            a,
            list.filter(ids, fn(b) {
              let x = get(table, a)
              let y = get(table, b)
              int.absolute_value(x.x - y.x) + int.absolute_value(x.y - y.y) == 1
            }),
          )
        })
        |> dict.from_list
      let assert Ok(first) = list.first(nodes)
      let floor = list.fold(nodes, first.size, fn(s, n) { int.min(s, n.size) })
      let open = list.filter(ids, fn(i) { get(table, i).used <= floor })
      let open_set = dict.from_list(list.map(open, fn(i) { #(i, True) }))
      let walls = list.filter(ids, fn(i) { !dict.has_key(open_set, i) })
      let empty = list.filter(ids, fn(i) { get(table, i).used == 0 })
      let positive =
        open
        |> list.map(fn(i) { get(table, i).used })
        |> list.filter(fn(u) { u > 0 })
        |> list.sort(int.compare)
      let max_size =
        list.fold(open, 0, fn(m, i) { int.max(m, get(table, i).size) })
      let no_merge = case positive {
        [a, b, ..] -> a > max_size - b
        _ -> True
      }
      let fast =
        list.length(empty) == 1
        && dict.has_key(open_set, goal)
        && dict.has_key(open_set, target)
        && positive != []
        && no_merge
        && list.all(walls, fn(w) {
          let wall = get(table, w)
          let assert Ok(min_used) = list.first(positive)
          wall.used > max_size
          && wall.size - wall.used < min_used
          && list.all(get(adj, w), fn(v) {
            let n = get(table, v)
            dict.has_key(open_set, v) || wall.used > n.size - n.used
          })
        })
      let initial = case fast {
        True -> {
          let assert Ok(h) = list.first(empty)
          Slide(h, goal)
        }
        False -> Full(list.map(nodes, fn(n) { n.used }), goal)
      }
      let next = fn(state) {
        case state {
          Slide(h, g) ->
            get(adj, h)
            |> list.filter(fn(a) { dict.has_key(open_set, a) })
            |> list.map(fn(a) {
              Slide(a, case a == g {
                True -> h
                False -> g
              })
            })
          Full(used, g) ->
            ids
            |> list.flat_map(fn(a) {
              case at(used, a) > 0 {
                False -> []
                True ->
                  get(adj, a)
                  |> list.filter(fn(b) {
                    at(used, a) <= get(table, b).size - at(used, b)
                  })
                  |> list.map(fn(b) {
                    let moved =
                      list.index_map(used, fn(u, i) {
                        case i == a, i == b {
                          True, _ -> 0
                          _, True -> u + at(used, a)
                          _, _ -> u
                        }
                      })
                    Full(moved, case a == g {
                      True -> b
                      False -> g
                    })
                  })
              }
            })
        }
      }
      search(
        [#(initial, 0)],
        [],
        dict.from_list([#(initial, True)]),
        target,
        next,
      )
    }
  }
}

pub fn main() {
  let sample =
    "/dev/grid/node-x0-y0 10T 0T 10T 0%\n/dev/grid/node-x1-y0 10T 6T 4T 60%"
  let assert 1 = solve(sample, False)
  let assert 1 = solve(sample, True)
  let assert 1 =
    solve(
      "/dev/grid/node-x0-y0 10T 3T 7T 30%\n/dev/grid/node-x1-y0 10T 6T 4T 60%",
      True,
    )
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
