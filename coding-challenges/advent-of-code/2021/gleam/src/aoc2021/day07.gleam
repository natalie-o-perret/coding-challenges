import aoc2021/util as u
import gleam/int
import gleam/list
import gleam/string

fn cost(xs: List(Int), p: Int, part: Int) -> Int {
  list.map(xs, fn(x) {
    let d = int.absolute_value(x - p)
    case part {
      1 -> d
      _ -> d * { d + 1 } / 2
    }
  })
  |> int.sum
}

pub fn solve(text: String, part: Int) -> Int {
  let assert True = u.matches(string.trim(text), "-?[0-9]+(,-?[0-9]+)*")
  let xs = u.ints(text) |> list.sort(int.compare)
  case part {
    1 -> cost(xs, u.at(xs, list.length(xs) / 2), part)
    _ -> {
      let mean = u.floor_div(int.sum(xs), list.length(xs))
      int.min(cost(xs, mean, part), cost(xs, mean + 1, part))
    }
  }
}

pub fn check() {
  let assert 37 = solve("16,1,2,0,4,2,7,1,2,14", 1)
  let assert 168 = solve("16,1,2,0,4,2,7,1,2,14", 2)
}
