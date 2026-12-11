import gleam/dict.{type Dict}
import gleam/list
import gleam/set.{type Set}
import gleam/string

type Entry {
  Entry(position: Int, outer: Bool)
}

type Maze {
  Maze(
    grid: Dict(Int, String),
    width: Int,
    height: Int,
    positions: List(Int),
    mates: Dict(Int, Int),
    inner: Set(Int),
  )
}

type Matrix =
  Dict(#(Int, Int), Int)

fn get(grid: Dict(Int, String), p: Int) -> String {
  case dict.get(grid, p) {
    Ok(c) -> c
    Error(_) -> " "
  }
}

fn upper(c: String) -> Bool {
  list.contains(string.to_graphemes("ABCDEFGHIJKLMNOPQRSTUVWXYZ"), c)
}

fn inside(x: Int, y: Int, width: Int, height: Int) -> Bool {
  x >= 0 && x < width && y >= 0 && y < height
}

fn neighbours(p: Int, width: Int, height: Int) -> List(Int) {
  let x = p % width
  let y = p / width
  [#(x - 1, y), #(x + 1, y), #(x, y - 1), #(x, y + 1)]
  |> list.filter(fn(q) { inside(q.0, q.1, width, height) })
  |> list.map(fn(q) { q.1 * width + q.0 })
}

fn flood(
  grid: Dict(Int, String),
  width: Int,
  height: Int,
  front: List(Int),
  back: List(Int),
  seen: Set(Int),
) -> Set(Int) {
  case front, back {
    [], [] -> seen
    [], _ -> flood(grid, width, height, list.reverse(back), [], seen)
    [p, ..rest], _ -> {
      let next =
        neighbours(p, width, height)
        |> list.filter(fn(q) { get(grid, q) == " " && !set.contains(seen, q) })
      let seen = list.fold(next, seen, set.insert)
      flood(
        grid,
        width,
        height,
        rest,
        list.append(list.reverse(next), back),
        seen,
      )
    }
  }
}

fn parse(text: String) -> Maze {
  let rows =
    text |> string.replace("\r", "") |> string.trim_end |> string.split("\n")
  let width =
    list.fold(rows, 0, fn(w, row) { int_max(w, string.length(row)) }) + 2
  let height = list.length(rows) + 2
  let #(grid, _) =
    list.fold(rows, #(dict.new(), 1), fn(state, row) {
      let #(grid, y) = state
      let #(grid, _) =
        list.fold(string.to_graphemes(row), #(grid, 1), fn(state, c) {
          let #(grid, x) = state
          let assert True = list.contains([" ", "#", "."], c) || upper(c)
          #(dict.insert(grid, y * width + x, c), x + 1)
        })
      #(grid, y + 1)
    })
  let exterior = flood(grid, width, height, [0], [], set.from_list([0]))
  let #(groups, used) =
    list.fold(dict.to_list(grid), #(dict.new(), set.new()), fn(state, cell) {
      let #(p, c) = cell
      case c {
        "." ->
          list.fold(
            [#(1, 0), #(-1, 0), #(0, 1), #(0, -1)],
            state,
            fn(state, delta) {
              let #(groups, used) = state
              let #(dx, dy) = delta
              let x = p % width
              let y = p / width
              let ax = x + dx
              let ay = y + dy
              let bx = x + 2 * dx
              let by = y + 2 * dy
              case
                inside(ax, ay, width, height)
                && inside(bx, by, width, height)
                && upper(get(grid, ay * width + ax))
                && upper(get(grid, by * width + bx))
              {
                False -> state
                True -> {
                  let a = ay * width + ax
                  let b = by * width + bx
                  let label = case dx + dy > 0 {
                    True -> get(grid, a) <> get(grid, b)
                    False -> get(grid, b) <> get(grid, a)
                  }
                  let nx = x + 3 * dx
                  let ny = y + 3 * dy
                  let outer =
                    !inside(nx, ny, width, height)
                    || set.contains(exterior, ny * width + nx)
                  let entries = case dict.get(groups, label) {
                    Ok(es) -> es
                    Error(_) -> []
                  }
                  #(
                    dict.insert(
                      groups,
                      label,
                      list.append(entries, [Entry(p, outer)]),
                    ),
                    used |> set.insert(a) |> set.insert(b),
                  )
                }
              }
            },
          )
        _ -> state
      }
    })
  let assert True =
    list.all(dict.to_list(grid), fn(cell) {
      !upper(cell.1) || set.contains(used, cell.0)
    })
  let assert Ok([Entry(aa, True)]) = dict.get(groups, "AA")
  let assert Ok([Entry(zz, True)]) = dict.get(groups, "ZZ")
  let #(positions, mates, inner) =
    list.fold(
      dict.to_list(groups),
      #([aa, zz], dict.from_list([#(0, 0), #(1, 1)]), set.new()),
      fn(state, group) {
        let #(positions, mates, inner) = state
        let #(label, entries) = group
        case label {
          "AA" | "ZZ" -> state
          _ -> {
            let assert [Entry(a, outside_a), Entry(b, outside_b)] = entries
            let assert True = outside_a != outside_b
            let i = list.length(positions)
            let inner =
              set.insert(inner, case outside_a {
                True -> i + 1
                False -> i
              })
            #(
              list.append(positions, [a, b]),
              mates |> dict.insert(i, i + 1) |> dict.insert(i + 1, i),
              inner,
            )
          }
        }
      },
    )
  let assert True = set.size(set.from_list(positions)) == list.length(positions)
  Maze(grid, width, height, positions, mates, inner)
}

fn int_max(a: Int, b: Int) -> Int {
  case a > b {
    True -> a
    False -> b
  }
}

fn indices(n: Int) -> List(Int) {
  list.repeat(Nil, n) |> list.index_map(fn(_, i) { i })
}

fn matrix(n: Int) -> Matrix {
  indices(n) |> list.map(fn(i) { #(#(i, i), 0) }) |> dict.from_list
}

fn value(d: Matrix, i: Int, j: Int) -> Int {
  case dict.get(d, #(i, j)) {
    Ok(v) -> v
    Error(_) -> -1
  }
}

fn improve(d: Matrix, i: Int, j: Int, v: Int) -> Matrix {
  case v >= 0 && { value(d, i, j) < 0 || v < value(d, i, j) } {
    True -> dict.insert(d, #(i, j), v)
    False -> d
  }
}

fn distances(
  maze: Maze,
  positive: Bool,
  front: List(Int),
  back: List(Int),
  seen: Dict(Int, Int),
) -> Dict(Int, Int) {
  case front, back {
    [], [] -> seen
    [], _ -> distances(maze, positive, list.reverse(back), [], seen)
    [p, ..rest], _ -> {
      let assert Ok(distance) = dict.get(seen, p)
      let terminals = list.take(maze.positions, 2)
      let next = case distance > 0 && list.contains(maze.positions, p) {
        True -> []
        False ->
          neighbours(p, maze.width, maze.height)
          |> list.filter(fn(q) {
            get(maze.grid, q) == "."
            && !dict.has_key(seen, q)
            && !{ positive && list.contains(terminals, q) }
          })
      }
      let seen =
        list.fold(next, seen, fn(seen, q) { dict.insert(seen, q, distance + 1) })
      distances(
        maze,
        positive,
        rest,
        list.append(list.reverse(next), back),
        seen,
      )
    }
  }
}

fn corridors(maze: Maze, positive: Bool) -> Matrix {
  let #(d, _) =
    list.fold(
      maze.positions,
      #(matrix(list.length(maze.positions)), 0),
      fn(state, start) {
        let #(d, i) = state
        case positive && i < 2 {
          True -> #(d, i + 1)
          False -> {
            let seen =
              distances(
                maze,
                positive,
                [start],
                [],
                dict.from_list([#(start, 0)]),
              )
            let #(d, _) =
              list.fold(maze.positions, #(d, 0), fn(state, p) {
                let #(d, j) = state
                let d = case dict.get(seen, p) {
                  Ok(distance) -> improve(d, i, j, distance)
                  Error(_) -> d
                }
                #(d, j + 1)
              })
            #(d, i + 1)
          }
        }
      },
    )
  d
}

fn close(d: Matrix, n: Int) -> Matrix {
  list.fold(indices(n), d, fn(d, k) {
    list.fold(indices(n), d, fn(d, i) {
      list.fold(indices(n), d, fn(d, j) {
        case value(d, i, k) >= 0 && value(d, k, j) >= 0 {
          True -> improve(d, i, j, value(d, i, k) + value(d, k, j))
          False -> d
        }
      })
    })
  })
}

fn balanced(
  positive: Matrix,
  mates: Dict(Int, Int),
  inner: Set(Int),
) -> Matrix {
  let n = dict.size(mates)
  let closed = close(positive, n)
  let nested =
    list.fold(set.to_list(inner), closed, fn(d, i) {
      let assert Ok(outer) = dict.get(mates, i)
      list.fold(indices(n), d, fn(d, j) {
        case j >= 2 && !set.contains(inner, j) && value(d, outer, j) >= 0 {
          True -> {
            let assert Ok(target) = dict.get(mates, j)
            improve(d, i, target, value(d, outer, j) + 2)
          }
          False -> d
        }
      })
    })
  case nested == closed {
    True -> closed
    False -> balanced(nested, mates, inner)
  }
}

fn recursive(
  root: Matrix,
  positive: Matrix,
  mates: Dict(Int, Int),
  inner: Set(Int),
) -> Int {
  // Balanced excursions reach a fixed point without a nesting-depth bound.
  let positive = balanced(positive, mates, inner)
  let root =
    dict.to_list(root)
    |> list.filter(fn(entry) {
      let #(i, j) = entry.0
      i == j
      || {
        { i < 2 || set.contains(inner, i) }
        && { j < 2 || set.contains(inner, j) }
      }
    })
    |> dict.from_list
  let root =
    list.fold(set.to_list(inner), root, fn(d, i) {
      let assert Ok(outer) = dict.get(mates, i)
      list.fold(indices(dict.size(mates)), d, fn(d, j) {
        case
          j >= 2 && !set.contains(inner, j) && value(positive, outer, j) >= 0
        {
          True -> {
            let assert Ok(target) = dict.get(mates, j)
            improve(d, i, target, value(positive, outer, j) + 2)
          }
          False -> d
        }
      })
    })
  value(close(root, dict.size(mates)), 0, 1)
}

pub fn answer(text: String, part2: Bool) -> Int {
  let maze = parse(text)
  let root = corridors(maze, False)
  case part2 {
    True -> recursive(root, corridors(maze, True), maze.mates, maze.inner)
    False -> {
      let root =
        list.fold(dict.to_list(maze.mates), root, fn(d, entry) {
          case entry.0 >= 2 {
            True -> improve(d, entry.0, entry.1, 1)
            False -> d
          }
        })
      value(close(root, list.length(maze.positions)), 0, 1)
    }
  }
}

pub const sample = "         A\n         A\n  #######.#########\n  #######.........#\n  #######.#######.#\n  #######.#######.#\n  #######.#######.#\n  #####  B    ###.#\nBC...##  C    ###.#\n  ##.##       ###.#\n  ##...DE  F  ###.#\n  #####    G  ###.#\n  #########.#####.#\nDE..#######...###.#\n  #.#########.###.#\nFG..#########.....#\n  ###########.#####\n             Z\n             Z"

pub fn checks() {
  let assert 23 = answer(sample, False)
  let assert 26 = answer(sample, True)
  let root =
    list.fold(
      [#(0, 2), #(3, 4), #(5, 7), #(6, 9), #(8, 1)],
      matrix(10),
      fn(d, edge) {
        d |> improve(edge.0, edge.1, 1) |> improve(edge.1, edge.0, 1)
      },
    )
  let positive =
    dict.to_list(root)
    |> list.filter(fn(entry) {
      entry.0.0 == entry.0.1 || { entry.0.0 >= 2 && entry.0.1 >= 2 }
    })
    |> dict.from_list
  let mates =
    dict.from_list([
      #(0, 0),
      #(1, 1),
      #(2, 3),
      #(3, 2),
      #(4, 5),
      #(5, 4),
      #(6, 7),
      #(7, 6),
      #(8, 9),
      #(9, 8),
    ])
  let assert 9 = recursive(root, positive, mates, set.from_list([2, 4, 6, 8]))
  let blocked = matrix(4) |> improve(0, 2, 1) |> improve(2, 1, 1)
  let assert -1 =
    recursive(
      blocked,
      matrix(4),
      dict.from_list([#(0, 0), #(1, 1), #(2, 3), #(3, 2)]),
      set.from_list([3]),
    )
}
