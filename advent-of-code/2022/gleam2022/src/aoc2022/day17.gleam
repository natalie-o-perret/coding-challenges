import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/string

type Point =
  #(Int, Int)

type Occupied =
  dict.Dict(Point, Nil)

type State {
  State(
    n: Int,
    jet: Int,
    occupied: Occupied,
    top: Int,
    seen: dict.Dict(#(Int, Int, List(Int)), #(Int, Int)),
    queries: List(Int),
    depth: Int,
    skipped: Int,
    accelerated: Bool,
  )
}

fn shape(n: Int) -> List(Point) {
  case n % 5 {
    0 -> [#(0, 0), #(1, 0), #(2, 0), #(3, 0)]
    1 -> [#(1, 0), #(0, 1), #(1, 1), #(2, 1), #(1, 2)]
    2 -> [#(0, 0), #(1, 0), #(2, 0), #(2, 1), #(2, 2)]
    3 -> [#(0, 0), #(0, 1), #(0, 2), #(0, 3)]
    _ -> [#(0, 0), #(1, 0), #(0, 1), #(1, 1)]
  }
}

fn moved(shape: List(Point), dx: Int, dy: Int) -> List(Point) {
  list.map(shape, fn(p) { #(p.0 + dx, p.1 + dy) })
}

fn valid(shape: List(Point), occupied: Occupied) -> Bool {
  list.all(shape, fn(p) {
    p.0 >= 0 && p.0 < 7 && p.1 > 0 && !dict.has_key(occupied, p)
  })
}

fn fall(
  shape: List(Point),
  occupied: Occupied,
  jets: List(String),
  jet: Int,
  lowest: Int,
) -> #(List(Point), Int, Int) {
  let pushed =
    moved(
      shape,
      case u.at(jets, jet) {
        "<" -> -1
        ">" -> 1
        _ -> panic as "Invalid jet"
      },
      0,
    )
  let shape = case valid(pushed, occupied) {
    True -> pushed
    False -> shape
  }
  let down = moved(shape, 0, -1)
  let lowest =
    int.min(
      lowest,
      list.append(pushed, down) |> list.map(fn(p) { p.1 }) |> u.minimum,
    )
  let jet = { jet + 1 } % list.length(jets)
  case valid(down, occupied) {
    True -> fall(down, occupied, jets, jet, lowest)
    False -> #(shape, jet, lowest)
  }
}

fn window(occupied: Occupied, top: Int, depth: Int) -> List(Int) {
  u.range(0, depth - 1)
  |> list.map(fn(dy) {
    let y = top - dy
    [1, 2, 4, 8, 16, 32, 64]
    |> list.index_map(fn(bit, x) {
      case y <= 0 || dict.has_key(occupied, #(x, y)) {
        True -> bit
        False -> 0
      }
    })
    |> u.sum
  })
}

fn simulate(
  state: State,
  target: Int,
  jets: List(String),
  accelerate: Bool,
) -> Int {
  case state.n == target {
    True -> state.top + state.skipped
    False -> {
      let #(settled, jet, lowest) =
        fall(
          moved(shape(state.n), 2, state.top + 4),
          state.occupied,
          jets,
          state.jet,
          state.top + 4,
        )
      let occupied =
        list.fold(settled, state.occupied, fn(occupied, p) {
          dict.insert(occupied, p, Nil)
        })
      let top =
        int.max(state.top, list.map(settled, fn(p) { p.1 }) |> u.maximum)
      let state =
        State(
          ..state,
          n: state.n + 1,
          jet: jet,
          occupied: occupied,
          top: top,
          queries: [lowest, ..state.queries],
        )
      case accelerate && !state.accelerated {
        False -> simulate(state, target, jets, accelerate)
        True -> {
          let key = #(state.n % 5, jet, window(occupied, top, state.depth))
          case dict.get(state.seen, key) {
            Ok(#(old_n, old_top)) -> {
              let period = state.n - old_n
              let lowest = state.queries |> list.take(period) |> u.minimum
              // Matching windows repeat by translation only when every period query stays inside them.
              case lowest > old_top - state.depth {
                True -> {
                  let cycles = { target - state.n } / period
                  simulate(
                    State(
                      ..state,
                      n: state.n + cycles * period,
                      skipped: cycles * { top - old_top },
                      accelerated: True,
                      seen: dict.new(),
                    ),
                    target,
                    jets,
                    accelerate,
                  )
                }
                False ->
                  simulate(
                    State(..state, depth: state.depth * 2, seen: dict.new()),
                    target,
                    jets,
                    accelerate,
                  )
              }
            }
            Error(_) ->
              simulate(
                State(
                  ..state,
                  seen: dict.insert(state.seen, key, #(state.n, top)),
                ),
                target,
                jets,
                accelerate,
              )
          }
        }
      }
    }
  }
}

fn tower(s: String, target: Int, accelerate: Bool) -> Int {
  let jets = string.to_graphemes(string.trim(s))
  let assert True =
    !list.is_empty(jets) && list.all(jets, fn(c) { c == "<" || c == ">" })
  simulate(
    State(0, 0, dict.new(), 0, dict.new(), [], 64, 0, False),
    target,
    jets,
    accelerate,
  )
}

pub fn height(s: String, target: Int) -> Int {
  tower(s, target, True)
}

pub fn height_literal(s: String, target: Int) -> Int {
  tower(s, target, False)
}

pub fn solve(s: String, part: Int) -> String {
  height(s, case part {
    1 -> 2022
    _ -> 1_000_000_000_000
  })
  |> int.to_string
}

pub fn self_test(_part: Int) {
  let assert 3068 = height(">>><<><>><<<>><>>><<<>>><<<><<<>><>><<>>", 2022)
  let assert 220 = height_literal("<", 100)
  let assert 260 = height_literal(">", 100)
  let assert 2_200_000_000_000 = height("<", 1_000_000_000_000)
  let assert 2_600_000_000_000 = height(">", 1_000_000_000_000)
  list.each(["<", ">", "<>", "><", "<<>>", "<<<>>>", ">><<><"], fn(jets) {
    list.each([1, 2, 5, 20, 100, 250], fn(n) {
      let assert True = height(jets, n) == height_literal(jets, n)
      Nil
    })
  })
}
