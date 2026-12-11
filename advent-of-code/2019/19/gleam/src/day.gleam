import gleam/dict.{type Dict}
import gleam/int
import intcode2019 as ic

fn beam(program: List(Int), x: Int, y: Int) -> Bool {
  case ic.execute(program, [x, y]) {
    [0] -> False
    [1] -> True
    _ -> panic as "Beam must return one boolean"
  }
}

fn get(d: Dict(Int, Int), i: Int) -> Int {
  case dict.get(d, i) {
    Ok(v) -> v
    Error(_) -> 0
  }
}

fn diagonal(
  probe: fn(Int, Int) -> Bool,
  size: Int,
  n: Int,
  x: Int,
  previous: Dict(Int, Int),
  older: Dict(Int, Int),
  current: Dict(Int, Int),
) -> Result(Int, Dict(Int, Int)) {
  case x > n {
    True -> Error(current)
    False -> {
      let y = n - x
      let edge = case probe(x, y) {
        False -> 0
        True ->
          1
          + int.min(
            get(previous, x - 1),
            int.min(get(previous, x), get(older, x - 1)),
          )
      }
      case edge >= size {
        True -> Ok({ x - size + 1 } * 10_000 + y - size + 1)
        False ->
          diagonal(
            probe,
            size,
            n,
            x + 1,
            previous,
            older,
            dict.insert(current, x, edge),
          )
      }
    }
  }
}

fn search(
  probe: fn(Int, Int) -> Bool,
  size: Int,
  n: Int,
  previous: Dict(Int, Int),
  older: Dict(Int, Int),
) -> Int {
  case diagonal(probe, size, n, 0, previous, older, dict.new()) {
    Ok(answer) -> answer
    Error(current) -> search(probe, size, n + 1, current, previous)
  }
}

pub fn square(probe: fn(Int, Int) -> Bool, size: Int) -> Int {
  let assert True = size > 0
  search(probe, size, 0, dict.new(), dict.new())
}

pub fn answer(text: String, part2: Bool) -> Int {
  let program = ic.parse(text)
  case part2 {
    True -> square(fn(x, y) { beam(program, x, y) }, 100)
    False ->
      int.range(0, 50, 0, fn(n, y) {
        int.range(0, 50, n, fn(n, x) {
          case beam(program, x, y) {
            True -> n + 1
            False -> n
          }
        })
      })
  }
}

pub fn checks() {
  ic.self_test()
  let assert 20_000 = square(fn(x, y) { x >= y }, 3)
  let assert 20_003 =
    square(fn(x, y) { x >= 2 && y >= 1 && #(x, y) != #(3, 2) }, 2)
  let assert True =
    beam(ic.parse("3,100,3,101,7,100,101,102,1008,102,0,102,4,102,99"), 4, 3)
}
