import gleam/int
import gleam/list
import gleam/string

fn gcd(a, b) {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

fn search(layers, delay, period) {
  case delay == period {
    True -> -1
    False ->
      case
        list.any(layers, fn(l) {
          let #(d, p, _) = l
          { delay + d } % p == 0
        })
      {
        True -> search(layers, delay + 1, period)
        False -> delay
      }
  }
}

pub fn solve(source: String, part: Int) -> Int {
  let layers =
    list.map(string.split(string.trim(source), "\n"), fn(line) {
      let assert [d, r] = string.split(string.trim(line), ": ")
      let assert Ok(d) = int.parse(d)
      let assert Ok(r) = int.parse(r)
      let assert True = d >= 0 && r > 0
      #(d, 2 * { r - 1 }, r)
    })
  case part {
    1 ->
      list.fold(layers, 0, fn(sum, l) {
        let #(d, p, r) = l
        case p == 0 || d % p == 0 {
          True -> sum + d * r
          False -> sum
        }
      })
    _ ->
      case list.any(layers, fn(l) { l.1 == 0 }) {
        True -> -1
        False -> {
          let period = list.fold(layers, 1, fn(a, l) { a / gcd(a, l.1) * l.1 })
          search(layers, 0, period)
        }
      }
  }
}
