import gleam/int
import gleam/list
import gleam/set
import gleam/string

fn modulo(a, b) {
  let r = a % b
  case r < 0 {
    True -> r + b
    False -> r
  }
}

fn gcd(a, b) {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

fn pair(text, prefix) {
  let assert True = string.starts_with(text, prefix)
  let assert [x, y] =
    text |> string.drop_start(string.length(prefix)) |> string.split(",")
  let assert Ok(x) = int.parse(x)
  let assert Ok(y) = int.parse(y)
  #(x, y)
}

fn score(robots, t, w, h) {
  let occupied =
    robots
    |> list.map(fn(r) {
      let #(x, y, vx, vy) = r
      #(modulo(x + t * vx, w), modulo(y + t * vy, h))
    })
    |> set.from_list
  let adjacent =
    occupied
    |> set.to_list
    |> list.fold(0, fn(sum, p) {
      let #(x, y) = p
      sum
      + case set.contains(occupied, #(x + 1, y)) {
        True -> 1
        False -> 0
      }
      + case set.contains(occupied, #(x, y + 1)) {
        True -> 1
        False -> 0
      }
    })
  #(
    adjacent - 4 * { list.length(robots) - set.size(occupied) },
    set.size(occupied),
  )
}

pub fn solve(source: String, tree: Bool, w: Int, h: Int) -> Int {
  let robots =
    source
    |> string.trim_end
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert [p, v] = string.split(string.trim_end(line), " ")
      let #(x, y) = pair(p, "p=")
      let #(vx, vy) = pair(v, "v=")
      #(x, y, vx, vy)
    })
  case tree {
    True -> {
      let #(time, _) =
        int.range(
          1,
          w / gcd(w, h) * h,
          #(0, score(robots, 0, w, h)),
          fn(acc, t) {
            let s = score(robots, t, w, h)
            case s.0 > acc.1.0 || s.0 == acc.1.0 && s.1 > acc.1.1 {
              True -> #(t, s)
              False -> acc
            }
          },
        )
      time
    }
    False -> {
      let q =
        list.fold(robots, #(0, 0, 0, 0), fn(q, r) {
          let #(x, y, vx, vy) = r
          let x = modulo(x + 100 * vx, w)
          let y = modulo(y + 100 * vy, h)
          case x == w / 2 || y == h / 2 {
            True -> q
            False ->
              case x > w / 2, y > h / 2 {
                False, False -> #(q.0 + 1, q.1, q.2, q.3)
                True, False -> #(q.0, q.1 + 1, q.2, q.3)
                False, True -> #(q.0, q.1, q.2 + 1, q.3)
                True, True -> #(q.0, q.1, q.2, q.3 + 1)
              }
          }
        })
      q.0 * q.1 * q.2 * q.3
    }
  }
}

pub fn check() {
  let assert 7 = solve("p=0,0 v=1,0\np=15,0 v=-1,0", True, 101, 103)
  let assert 0 = solve("p=0,0 v=0,0", False, 101, 103)
}
