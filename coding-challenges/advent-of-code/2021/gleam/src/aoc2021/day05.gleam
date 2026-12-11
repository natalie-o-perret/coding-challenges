import aoc2021/util as u
import gleam/dict
import gleam/int
import gleam/list

pub fn solve(text: String, part: Int) -> Int {
  let points =
    list.flat_map(u.lines(text), fn(line) {
      let assert True =
        u.matches(line, "-?[0-9]+,-?[0-9]+ -> -?[0-9]+,-?[0-9]+")
      let assert [x, y, a, b] = u.ints(line)
      let dx = a - x
      let dy = b - y
      let assert True =
        dx == 0 || dy == 0 || int.absolute_value(dx) == int.absolute_value(dy)
      case part == 2 || dx == 0 || dy == 0 {
        False -> []
        True ->
          list.map(
            u.range(0, int.max(int.absolute_value(dx), int.absolute_value(dy))),
            fn(i) { #(x + i * u.sign(dx), y + i * u.sign(dy)) },
          )
      }
    })
  points
  |> u.frequencies
  |> dict.values
  |> list.filter(fn(n) { n >= 2 })
  |> list.length
}

pub fn check() {
  let assert [-3, 2, 1, -2] = u.ints("-3,2 -> 1,-2")
  let assert 1 = solve("0,0 -> 2,0\n1,0 -> 1,2", 1)
  let assert 1 = solve("0,0 -> 2,2\n2,0 -> 0,2", 2)
}
