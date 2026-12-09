import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

type State {
  State(positions: List(Int), keys: Int)
}

type Queue {
  Empty
  Node(Int, State, List(Queue))
}

type Maze {
  Maze(grid: Dict(Int, Int), width: Int, height: Int, goal: Int)
}

type Move {
  Move(p: Int, key: Int, steps: Int)
}

fn bit(i: Int) -> Int {
  int.bitwise_shift_left(1, i)
}

fn merge(a: Queue, b: Queue) -> Queue {
  case a, b {
    Empty, _ -> b
    _, Empty -> a
    Node(c, s, children), Node(d, _, _) if c <= d -> Node(c, s, [b, ..children])
    _, Node(c, s, children) -> Node(c, s, [a, ..children])
  }
}

fn pairs(heaps: List(Queue)) -> Queue {
  case heaps {
    [] -> Empty
    [a] -> a
    [a, b, ..rest] -> merge(merge(a, b), pairs(rest))
  }
}

fn get(grid: Dict(Int, Int), p: Int) -> Int {
  case dict.get(grid, p) {
    Ok(c) -> c
    Error(_) -> 35
  }
}

fn adjacent(maze: Maze, p: Int) -> List(Int) {
  let x = p % maze.width
  let y = p / maze.width
  [#(x - 1, y), #(x + 1, y), #(x, y - 1), #(x, y + 1)]
  |> list.filter_map(fn(p) {
    case p.0 >= 0 && p.0 < maze.width && p.1 >= 0 && p.1 < maze.height {
      True -> Ok(p.1 * maze.width + p.0)
      False -> Error(Nil)
    }
  })
}

fn bfs(
  maze: Maze,
  held: Int,
  front: List(#(Int, Int)),
  back: List(#(Int, Int)),
  seen: Dict(Int, Nil),
  found: List(Move),
) -> List(Move) {
  case front, back {
    [], [] -> found
    [], _ -> bfs(maze, held, list.reverse(back), [], seen, found)
    [#(p, d), ..rest], _ -> {
      let #(back, seen, found) =
        list.fold(adjacent(maze, p), #(back, seen, found), fn(acc, p) {
          let #(back, seen, found) = acc
          let c = get(maze.grid, p)
          let locked =
            c >= 65 && c <= 90 && int.bitwise_and(held, bit(c - 65)) == 0
          case c == 35 || locked || dict.has_key(seen, p) {
            True -> acc
            False -> {
              let seen = dict.insert(seen, p, Nil)
              let key = case c >= 97 && c <= 122 {
                True -> bit(c - 97)
                False -> 0
              }
              case key != 0 && int.bitwise_and(held, key) == 0 {
                True -> #(back, seen, [Move(p, key, d + 1), ..found])
                False -> #([#(p, d + 1), ..back], seen, found)
              }
            }
          }
        })
      bfs(maze, held, rest, back, seen, found)
    }
  }
}

fn search(
  maze: Maze,
  queue: Queue,
  best: Dict(State, Int),
  cache: Dict(#(Int, Int), List(Move)),
) -> Int {
  case queue {
    Empty -> panic as "Unreachable keys"
    Node(distance, state, children) -> {
      let queue = pairs(children)
      case dict.get(best, state) {
        Ok(d) if d < distance -> search(maze, queue, best, cache)
        _ ->
          case state.keys == maze.goal {
            True -> distance
            False -> {
              let #(queue, best, cache) =
                list.index_fold(
                  state.positions,
                  #(queue, best, cache),
                  fn(acc, p, r) {
                    let #(queue, best, cache) = acc
                    let key = #(p, state.keys)
                    let #(moves, cache) = case dict.get(cache, key) {
                      Ok(moves) -> #(moves, cache)
                      Error(_) -> {
                        let moves =
                          bfs(
                            maze,
                            state.keys,
                            [#(p, 0)],
                            [],
                            dict.from_list([#(p, Nil)]),
                            [],
                          )
                        #(moves, dict.insert(cache, key, moves))
                      }
                    }
                    let #(queue, best) =
                      list.fold(moves, #(queue, best), fn(acc, m) {
                        let #(queue, best) = acc
                        let positions =
                          list.index_map(state.positions, fn(old, i) {
                            case i == r {
                              True -> m.p
                              False -> old
                            }
                          })
                        let next =
                          State(positions, int.bitwise_or(state.keys, m.key))
                        let cost = distance + m.steps
                        case dict.get(best, next) {
                          Ok(old) if old <= cost -> acc
                          _ -> #(
                            merge(queue, Node(cost, next, [])),
                            dict.insert(best, next, cost),
                          )
                        }
                      })
                    #(queue, best, cache)
                  },
                )
              search(maze, queue, best, cache)
            }
          }
      }
    }
  }
}

pub fn answer(text: String, part2: Bool) -> Int {
  let rows =
    string.split(string.trim(text), "\n")
    |> list.map(fn(r) {
      string.to_utf_codepoints(string.trim(r))
      |> list.map(string.utf_codepoint_to_int)
    })
  let assert [first, ..] = rows
  let w = list.length(first)
  let h = list.length(rows)
  let assert True = w > 0 && list.all(rows, fn(r) { list.length(r) == w })
  let grid =
    list.flatten(rows)
    |> list.index_map(fn(c, i) {
      let assert True =
        c == 35
        || c == 46
        || c == 64
        || c >= 65
        && c <= 90
        || c >= 97
        && c <= 122
      #(i, c)
    })
    |> dict.from_list
  let starts =
    dict.to_list(grid)
    |> list.filter_map(fn(p) {
      case p.1 {
        64 -> Ok(p.0)
        _ -> Error(Nil)
      }
    })
  let #(grid, starts) = case part2, starts {
    True, [p] -> {
      let x = p % w
      let y = p / w
      let assert True = x > 0 && x < w - 1 && y > 0 && y < h - 1
      let around =
        list.flat_map([-1, 0, 1], fn(dy) {
          list.map([-1, 0, 1], fn(dx) { p + dy * w + dx })
        })
      let assert True =
        list.all(around, fn(p) {
          let c = get(grid, p)
          c == 46 || c == 64
        })
      #(
        list.fold([p, p - 1, p + 1, p - w, p + w], grid, fn(g, p) {
          dict.insert(g, p, 35)
        }),
        [p - w - 1, p - w + 1, p + w - 1, p + w + 1],
      )
    }
    _, _ -> #(grid, starts)
  }
  let assert True =
    list.length(starts)
    == case part2 {
      True -> 4
      False -> 1
    }
  let goal =
    dict.values(grid)
    |> list.fold(0, fn(goal, c) {
      case c >= 97 && c <= 122 {
        True -> {
          let key = bit(c - 97)
          let assert 0 = int.bitwise_and(goal, key)
          int.bitwise_or(goal, key)
        }
        False -> goal
      }
    })
  let state = State(starts, 0)
  search(
    Maze(grid, w, h, goal),
    Node(0, state, []),
    dict.from_list([#(state, 0)]),
    dict.new(),
  )
}

pub fn checks() {
  let assert 8 = answer("#########\n#b.A.@.a#\n#########", False)
  let assert 4 = answer("#######\n#@.a.b#\n#######", False)
  let assert 8 =
    answer(
      "#######\n#a.#Cd#\n##...##\n##.@.##\n##...##\n#cB#Ab#\n#######",
      True,
    )
  let assert 24 =
    answer(
      "###############\n#d.ABC.#.....a#\n######@#@######\n###############\n######@#@######\n#b.....#.....c#\n###############",
      True,
    )
}
