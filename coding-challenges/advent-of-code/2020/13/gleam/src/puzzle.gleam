import gleam/int
import gleam/list
import gleam/string

fn natural(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_graphemes(s), fn(c) {
      string.contains("0123456789", c)
    })
  let assert Ok(n) = int.parse(s)
  n
}

fn modulo(n: Int, m: Int) -> Int {
  { n % m + m } % m
}

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

fn euclid(r: Int, s: Int, x: Int, y: Int) -> Int {
  case s {
    0 -> {
      let assert 1 = r
      x
    }
    _ -> euclid(s, r % s, y, x - r / s * y)
  }
}

pub fn solve(source: String, part: Int) -> Int {
  let assert [time, schedule] =
    source |> string.trim |> string.split("\n") |> list.map(string.trim)
  let time = natural(time)
  let buses =
    schedule
    |> string.split(",")
    |> list.index_map(fn(s, offset) { #(offset, s) })
    |> list.filter(fn(p) { p.1 != "x" })
    |> list.map(fn(p) {
      let b = natural(p.1)
      let assert True = b > 0
      #(p.0, b)
    })
  let assert True = buses != []
  case part {
    1 -> {
      let waits = list.map(buses, fn(p) { #(modulo(0 - time, p.1), p.1) })
      let assert Ok(#(wait, bus)) =
        list.reduce(waits, fn(a, b) {
          case a.0 < b.0 || a.0 == b.0 && a.1 <= b.1 {
            True -> a
            False -> b
          }
        })
      wait * bus
    }
    _ -> {
      let #(t, _) =
        list.fold(buses, #(0, 1), fn(state, bus) {
          let #(t, period) = state
          let #(offset, b) = bus
          let g = gcd(period, b)
          let delta = 0 - offset - t
          let assert True = delta % g == 0 as "Inconsistent schedule"
          let m = b / g
          let step = case m {
            1 -> 0
            _ -> modulo(delta / g * euclid(period / g, m, 1, 0), m)
          }
          let period_next = period * m
          #(modulo(t + period * step, period_next), period_next)
        })
      t
    }
  }
}

pub fn check() {
  let assert 295 = solve("939\n7,13,x,x,59,x,31,19", 1)
  let assert 1_068_781 = solve("939\n7,13,x,x,59,x,31,19", 2)
  let assert 6 = solve("0\n6,x,8", 2)
  let assert 0 = solve("10\n5,7", 1)
}
