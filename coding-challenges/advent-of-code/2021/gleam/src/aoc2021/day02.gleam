import aoc2021/util as u
import gleam/list
import gleam/string

pub fn solve(text: String, part: Int) -> Int {
  let #(x, depth, _) =
    list.fold(u.lines(text), #(0, 0, 0), fn(state, line) {
      let assert True = u.matches(line, "(forward|up|down) [0-9]+")
      let assert [command, amount] = string.split(line, " ")
      let n = u.number(amount)
      let #(x, d, aim) = state
      case command, part {
        "forward", 2 -> #(x + n, d + aim * n, aim)
        "forward", _ -> #(x + n, d, aim)
        "down", 2 -> #(x, d, aim + n)
        "up", 2 -> #(x, d, aim - n)
        "down", _ -> #(x, d + n, aim)
        "up", _ -> #(x, d - n, aim)
        _, _ -> panic as "Invalid command"
      }
    })
  x * depth
}

pub fn check() {
  let assert 12 = solve("down 2\nforward 3\ndown 2", 1)
  let assert 18 = solve("down 2\nforward 3\ndown 2", 2)
}
