import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/set
import gleam/string

fn at(values: List(a), index: Int) -> a {
  let assert Ok(value) = values |> list.drop(index) |> list.first
  value
}

fn parse(source: String) -> List(List(Int)) {
  let particles =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
    |> list.map(fn(line) {
      let assert [p, v, a] = string.split(line, ", ")
      [#(p, "p=<"), #(v, "v=<"), #(a, "a=<")]
      |> list.flat_map(fn(pair) {
        let text = string.trim(pair.0)
        let assert True =
          string.starts_with(text, pair.1) && string.ends_with(text, ">")
        let assert [x, y, z] =
          text
          |> string.drop_start(3)
          |> string.drop_end(1)
          |> string.split(",")
        [x, y, z]
        |> list.map(fn(s) {
          let assert Ok(n) = int.parse(string.trim(s))
          n
        })
      })
    })
  let assert True = !list.is_empty(particles)
  particles
}

fn key(p: List(Int)) -> #(Int, Int, Int) {
  list.fold([0, 1, 2], #(0, 0, 0), fn(k, axis) {
    let x = at(p, axis)
    let v = at(p, axis + 3)
    let a = at(p, axis + 6)
    let n = case a != 0, v != 0 {
      True, _ -> a
      _, True -> v
      _, _ -> x
    }
    let s = case n > 0, n < 0 {
      True, _ -> 1
      _, True -> -1
      _, _ -> 0
    }
    #(k.0 + s * a, k.1 + s * { a + 2 * v }, k.2 + s * 2 * x)
  })
}

fn less(a: #(Int, Int, Int), b: #(Int, Int, Int)) -> Bool {
  a.0 < b.0 || a.0 == b.0 && { a.1 < b.1 || a.1 == b.1 && a.2 < b.2 }
}

pub fn closest(source: String) -> Int {
  let assert [first, ..rest] = parse(source)
  rest
  |> list.index_map(fn(p, i) { #(i + 1, key(p)) })
  |> list.fold(#(0, key(first)), fn(best, candidate) {
    case less(candidate.1, best.1) {
      True -> candidate
      False -> best
    }
  })
  |> fn(best) { best.0 }
}

fn sqrt(n: Int, low: Int, high: Int) -> Int {
  case high - low <= 1 {
    True -> low
    False -> {
      let mid = { low + high } / 2
      case mid * mid <= n {
        True -> sqrt(n, mid, high)
        False -> sqrt(n, low, mid)
      }
    }
  }
}

fn roots(a: Int, b: Int, c: Int) -> Option(List(Int)) {
  case a == 0, b == 0 {
    True, True ->
      case c {
        0 -> None
        _ -> Some([])
      }
    True, False ->
      Some(case -c % b == 0 && -c / b >= 0 {
        True -> [-c / b]
        False -> []
      })
    False, _ -> {
      let d = b * b - 4 * a * c
      case d < 0 {
        True -> Some([])
        False -> {
          let r = sqrt(d, 0, d + 1)
          Some(case r * r == d {
            False -> []
            True ->
              [-b - r, -b + r]
              |> list.filter(fn(n) { n % { 2 * a } == 0 && n / { 2 * a } >= 0 })
              |> list.map(fn(n) { n / { 2 * a } })
              |> list.unique
          })
        }
      }
    }
  }
}

fn collision(left: List(Int), right: List(Int)) -> List(Int) {
  list.fold([0, 1, 2], None, fn(times, axis) {
    let p = at(left, axis) - at(right, axis)
    let v = at(left, axis + 3) - at(right, axis + 3)
    let a = at(left, axis + 6) - at(right, axis + 6)
    case roots(a, a + 2 * v, 2 * p), times {
      None, _ -> times
      Some(t), None -> Some(t)
      Some(t), Some(previous) ->
        Some(list.filter(previous, fn(n) { list.contains(t, n) }))
    }
  })
  |> option.unwrap([0])
}

pub fn survivors(source: String) -> Int {
  let particles = parse(source) |> list.index_map(fn(p, i) { #(i, p) })
  let events =
    list.fold(particles, dict.new(), fn(events, left) {
      particles
      |> list.take(left.0)
      |> list.fold(events, fn(events, right) {
        collision(left.1, right.1)
        |> list.fold(events, fn(events, time) {
          let pairs = case dict.get(events, time) {
            Ok(pairs) -> pairs
            Error(_) -> []
          }
          dict.insert(events, time, [#(left.0, right.0), ..pairs])
        })
      })
    })
  let alive = particles |> list.map(fn(p) { p.0 }) |> set.from_list
  events
  |> dict.to_list
  |> list.sort(fn(a, b) { int.compare(a.0, b.0) })
  |> list.fold(alive, fn(alive, event) {
    let removed =
      event.1
      |> list.filter(fn(pair) {
        set.contains(alive, pair.0) && set.contains(alive, pair.1)
      })
      |> list.flat_map(fn(pair) { [pair.0, pair.1] })
    list.fold(removed, alive, fn(alive, i) { set.delete(alive, i) })
  })
  |> set.size
}
