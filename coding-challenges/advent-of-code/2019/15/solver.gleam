import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import intcode2019 as ic

const directions = [#(0, -1), #(0, 1), #(-1, 0), #(1, 0)]

type Point =
  #(Int, Int)

type Droid =
  #(Point, ic.Vm, Int)

type Node =
  #(Point, Int)

fn move(vm: ic.Vm, command: Int) -> #(ic.Vm, Int) {
  let #(vm, event) = ic.run(ic.enqueue(vm, [command]))
  let assert ic.Output(status) = event
  let assert True = status >= 0 && status <= 2
  let #(vm, event) = ic.run(vm)
  let assert ic.Blocked = event
  #(vm, status)
}

fn bfs(
  front: List(Droid),
  back: List(Droid),
  tiles: Dict(Point, Int),
  oxygen: Result(#(Point, Int), Nil),
) -> #(Dict(Point, Int), Point, Int) {
  case front {
    [] ->
      case back {
        [] -> {
          let assert Ok(#(p, distance)) = oxygen
          #(tiles, p, distance)
        }
        _ -> bfs(list.reverse(back), [], tiles, oxygen)
      }
    [#(p, vm, steps), ..rest] -> {
      let state =
        list.index_fold(directions, #(back, tiles, oxygen), fn(state, d, k) {
          let q = #(p.0 + d.0, p.1 + d.1)
          case dict.has_key(state.1, q) {
            True -> state
            False -> {
              let #(next, status) = move(vm, k + 1)
              let back = case status {
                0 -> state.0
                _ -> [#(q, next, steps + 1), ..state.0]
              }
              let oxygen = case status {
                2 -> {
                  let assert Error(_) = state.2
                  Ok(#(q, steps + 1))
                }
                _ -> state.2
              }
              #(back, dict.insert(state.1, q, status), oxygen)
            }
          }
        })
      bfs(rest, state.0, state.1, state.2)
    }
  }
}

fn explore(program) {
  bfs(
    [#(#(0, 0), ic.new(program), 0)],
    [],
    dict.from_list([#(#(0, 0), 1)]),
    Error(Nil),
  )
}

fn fill_bfs(
  front: List(Node),
  back: List(Node),
  tiles: Dict(Point, Int),
  seen: Dict(Point, Nil),
  longest: Int,
) -> Int {
  case front {
    [] ->
      case back {
        [] -> longest
        _ -> fill_bfs(list.reverse(back), [], tiles, seen, longest)
      }
    [#(p, steps), ..rest] -> {
      let state =
        list.fold(directions, #(back, seen), fn(state, d) {
          let q = #(p.0 + d.0, p.1 + d.1)
          case dict.get(tiles, q) {
            Ok(status) if status != 0 ->
              case dict.has_key(state.1, q) {
                True -> state
                False -> #(
                  [#(q, steps + 1), ..state.0],
                  dict.insert(state.1, q, Nil),
                )
              }
            _ -> state
          }
        })
      fill_bfs(rest, state.0, tiles, state.1, int.max(longest, steps))
    }
  }
}

fn fill(tiles, oxygen) {
  fill_bfs([#(oxygen, 0)], [], tiles, dict.from_list([#(oxygen, Nil)]), 0)
}

pub fn solve(text: String, part: Int) -> String {
  let #(tiles, oxygen, distance) = explore(ic.parse(text))
  int.to_string(case part {
    1 -> distance
    _ -> fill(tiles, oxygen)
  })
}

pub fn self_test() {
  let #(tiles, oxygen, distance) =
    explore([
      3,
      200,
      1008,
      201,
      0,
      202,
      1005,
      202,
      21,
      1008,
      200,
      2,
      202,
      1005,
      202,
      42,
      104,
      0,
      1105,
      1,
      0,
      1008,
      200,
      1,
      202,
      1005,
      202,
      33,
      104,
      0,
      1105,
      1,
      0,
      1101,
      1,
      0,
      201,
      104,
      2,
      1105,
      1,
      0,
      1101,
      0,
      0,
      201,
      104,
      1,
      1105,
      1,
      0,
    ])
  let assert 1 = distance
  let assert #(0, -1) = oxygen
  let assert 8 = dict.size(tiles)
  let assert 1 = fill(tiles, oxygen)
}
