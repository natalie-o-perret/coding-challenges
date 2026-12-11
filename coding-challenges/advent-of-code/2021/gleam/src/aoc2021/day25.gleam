import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/list

type State =
  #(Dict(u.Point, Nil), Dict(u.Point, Nil))

fn run(
  state: State,
  w: Int,
  h: Int,
  n: Int,
  seen: Dict(State, Nil),
) -> Result(Int, Nil) {
  case dict.has_key(seen, state) {
    True -> Error(Nil)
    False -> {
      let #(east, south) = state
      let occupied = dict.merge(east, south)
      let next_east =
        dict.keys(east)
        |> list.map(fn(p) {
          let next = #({ p.0 + 1 } % w, p.1)
          case dict.has_key(occupied, next) {
            True -> p
            False -> next
          }
        })
        |> u.set
      let occupied = dict.merge(next_east, south)
      let next_south =
        dict.keys(south)
        |> list.map(fn(p) {
          let next = #(p.0, { p.1 + 1 } % h)
          case dict.has_key(occupied, next) {
            True -> p
            False -> next
          }
        })
        |> u.set
      let next = #(next_east, next_south)
      case state == next {
        True -> Ok(n)
        False -> run(next, w, h, n + 1, dict.insert(seen, state, Nil))
      }
    }
  }
}

pub fn settling_step(text: String) -> Result(Int, Nil) {
  let #(w, h, grid) = u.grid(text, ".>v")
  let cells = fn(c) {
    dict.to_list(grid)
    |> list.filter(fn(p) { p.1 == c })
    |> list.map(fn(p) { p.0 })
    |> u.set
  }
  run(#(cells(">"), cells("v")), w, h, 1, dict.new())
}

pub fn solve(text: String) -> Int {
  let assert Ok(n) = settling_step(text)
  n
}

pub fn check() {
  let assert Ok(1) = settling_step(">v")
  let assert Error(Nil) = settling_step(">.")
}
