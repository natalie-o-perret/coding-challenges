import gleam/int
import gleam/list
import gleam/string

fn gcd(a, b) {
  case b {
    0 -> #(a, 1, 0)
    _ -> {
      let #(g, x, y) = gcd(b, a % b)
      #(g, y, x - a / b * y)
    }
  }
}

fn floor(a, b) {
  a
  / b
  - case a % b < 0 {
    True -> 1
    False -> 0
  }
}

fn valid(a, b, limit) {
  a >= 0 && b >= 0 && { limit < 0 || a <= limit && b <= limit }
}

pub fn cost(v: #(Int, Int, Int, Int, Int, Int), limit: Int) -> Int {
  let #(ax, ay, bx, by, px, py) = v
  let det = ax * by - ay * bx
  case det != 0 {
    True -> {
      let na = px * by - py * bx
      let nb = ax * py - ay * px
      case na % det == 0 && nb % det == 0 && valid(na / det, nb / det, limit) {
        True -> 3 * { na / det } + nb / det
        False -> 0
      }
    }
    False ->
      case ax * py != ay * px || bx * py != by * px {
        True -> 0
        False -> {
          let #(u, v, t) = case ax != 0 || bx != 0 {
            True -> #(ax, bx, px)
            False -> #(ay, by, py)
          }
          case u, v {
            0, 0 -> 0
            0, _ ->
              case t % v == 0 && valid(0, t / v, limit) {
                True -> t / v
                False -> 0
              }
            _, 0 ->
              case t % u == 0 && valid(t / u, 0, limit) {
                True -> 3 * { t / u }
                False -> 0
              }
            _, _ -> {
              let #(g, x, y) = gcd(u, v)
              case t % g != 0 {
                True -> 0
                False -> {
                  let a = x * { t / g }
                  let b = y * { t / g }
                  let da = v / g
                  let db = u / g
                  let lo = case limit < 0 {
                    True -> -floor(a, da)
                    False -> int.max(-floor(a, da), -floor(limit - b, db))
                  }
                  let hi = case limit < 0 {
                    True -> floor(b, db)
                    False -> int.min(floor(b, db), floor(limit - a, da))
                  }
                  let k = case 3 * da >= db {
                    True -> lo
                    False -> hi
                  }
                  case lo > hi {
                    True -> 0
                    False -> 3 * { a + k * da } + b - k * db
                  }
                }
              }
            }
          }
        }
      }
  }
}

fn pair(line, prefix, separator) {
  let assert True = string.starts_with(line, prefix)
  let rest = string.drop_start(line, string.length(prefix))
  let assert [x, y] = string.split(rest, separator)
  let assert Ok(x) = int.parse(x)
  let assert Ok(y) = int.parse(y)
  let assert True = x >= 0 && y >= 0
  #(x, y)
}

pub fn solve(source: String, shifted: Bool) -> Int {
  source
  |> string.replace("\r\n", "\n")
  |> string.trim
  |> string.split("\n\n")
  |> list.fold(0, fn(total, block) {
    let assert [a, b, p] = string.split(block, "\n")
    let #(ax, ay) = pair(a, "Button A: X+", ", Y+")
    let #(bx, by) = pair(b, "Button B: X+", ", Y+")
    let #(px, py) = pair(p, "Prize: X=", ", Y=")
    let offset = case shifted {
      True -> 10_000_000_000_000
      False -> 0
    }
    total
    + cost(#(ax, ay, bx, by, px + offset, py + offset), case shifted {
      True -> -1
      False -> 100
    })
  })
}

pub fn check() {
  let assert 280 = cost(#(94, 34, 22, 67, 8400, 5400), 100)
  let assert 4 = cost(#(2, 2, 1, 1, 4, 4), -1)
  let assert 2 = cost(#(1, 1, 4, 4, 8, 8), -1)
  let assert 7 = cost(#(0, 2, 0, 3, 0, 7), -1)
}
