import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/int
import gleam/list

type Box =
  List(#(Int, Int))

fn intersection(a: Box, b: Box) -> Result(Box, Nil) {
  let pairs =
    list.map2(a, b, fn(a, b) { #(int.max(a.0, b.0), int.min(a.1, b.1)) })
  case list.all(pairs, fn(p) { p.0 <= p.1 }) {
    True -> Ok(pairs)
    False -> Error(Nil)
  }
}

fn reboot(terms: Dict(Box, Int), box: Box, on: Bool) -> Dict(Box, Int) {
  let changes =
    dict.fold(terms, dict.new(), fn(m, other, sign) {
      case intersection(box, other) {
        Ok(overlap) -> u.add(m, overlap, -sign)
        Error(_) -> m
      }
    })
  let changes = case on {
    True -> u.add(changes, box, 1)
    False -> changes
  }
  dict.fold(changes, terms, fn(m, box, sign) {
    let n = u.get(m, box, 0) + sign
    case n {
      0 -> dict.delete(m, box)
      _ -> dict.insert(m, box, n)
    }
  })
}

pub fn solve(text: String, part: Int) -> Int {
  let terms =
    list.fold(u.lines(text), dict.new(), fn(terms, line) {
      let assert True =
        u.matches(
          line,
          "(on|off) x=-?[0-9]+\\.\\.-?[0-9]+,y=-?[0-9]+\\.\\.-?[0-9]+,z=-?[0-9]+\\.\\.-?[0-9]+",
        )
      let assert [x, a, y, b, z, c] = u.ints(line)
      let box = [#(x, a), #(y, b), #(z, c)]
      let assert True = list.all(box, fn(p) { p.0 <= p.1 })
      let box = case part {
        1 -> intersection(box, [#(-50, 50), #(-50, 50), #(-50, 50)])
        _ -> Ok(box)
      }
      case box {
        Error(_) -> terms
        Ok(box) -> reboot(terms, box, u.matches(line, "on .*"))
      }
    })
  dict.fold(terms, 0, fn(n, box, sign) {
    n + sign * int.product(list.map(box, fn(p) { p.1 - p.0 + 1 }))
  })
}

pub fn check() {
  let text =
    "on x=10..12,y=10..12,z=10..12\non x=11..13,y=11..13,z=11..13\noff x=9..11,y=9..11,z=9..11\non x=10..10,y=10..10,z=10..10"
  let assert 39 = solve(text, 2)
  let assert 1 = solve("on x=-51..-50,y=0..0,z=0..0", 1)
}
