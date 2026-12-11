import gleam/int
import gleam/list
import gleam/string

fn modulo(x: Int, n: Int) -> Int {
  { { x % n } + n } % n
}

fn egcd(r: Int, s: Int, t: Int, u: Int, n: Int) -> Int {
  case s {
    0 -> {
      let assert 1 = r
      modulo(t, n)
    }
    _ -> egcd(s, r - r / s * s, u, t - r / s * u, n)
  }
}

fn inverse(a: Int, n: Int) -> Int {
  egcd(n, modulo(a, n), 0, 1, n)
}

fn affine(text: String, n: Int) -> #(Int, Int) {
  let assert True = n > 1
  text
  |> string.split("\n")
  |> list.filter(fn(l) { string.trim(l) != "" })
  |> list.fold(#(1, 0), fn(pair, raw) {
    let line = string.trim(raw)
    let #(c, d) = case line {
      "deal into new stack" -> #(-1, -1)
      _ ->
        case string.split(line, " ") {
          ["cut", v] -> {
            let assert Ok(v) = int.parse(v)
            #(1, -v)
          }
          ["deal", "with", "increment", v] -> {
            let assert Ok(v) = int.parse(v)
            let _ = inverse(v, n)
            #(v, 0)
          }
          _ -> panic as "Unknown shuffle"
        }
    }
    #(modulo(c * pair.0, n), modulo(c * pair.1 + d, n))
  })
}

fn power(a: Int, b: Int, e: Int, c: Int, d: Int, n: Int) -> #(Int, Int) {
  case e {
    0 -> #(c, d)
    _ -> {
      let #(c, d) = case e % 2 {
        1 -> #(modulo(a * c, n), modulo(a * d + b, n))
        _ -> #(c, d)
      }
      power(modulo(a * a, n), modulo(a * b + b, n), e / 2, c, d, n)
    }
  }
}

pub fn shuffle(
  text: String,
  n: Int,
  count: Int,
  pos: Int,
  backwards: Bool,
) -> Int {
  let assert True = count >= 0
  let #(a, b) = affine(text, n)
  let #(a, b) = power(a, b, count, 1, 0, n)
  modulo(
    case backwards {
      True -> { pos - b } * inverse(a, n)
      False -> a * pos + b
    },
    n,
  )
}

pub fn answer(text: String, part2: Bool) -> Int {
  case part2 {
    True -> shuffle(text, 119_315_717_514_047, 101_741_582_076_661, 2020, True)
    False -> shuffle(text, 10_007, 1, 2019, False)
  }
}

pub fn checks() {
  let s = "deal with increment 7\ndeal into new stack\ndeal into new stack"
  let assert [0, 3, 6, 9, 2, 5, 8, 1, 4, 7] =
    int.range(0, 10, [], fn(a, i) { [shuffle(s, 10, 1, i, True), ..a] })
    |> list.reverse
  let assert 5 = shuffle("cut -3", 10, 7, 4, False)
  let assert 4 = shuffle("cut -3", 10, 7, 5, True)
  let n =
    100_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_000_007
  let assert True =
    shuffle("cut 123456789012345678901234567890", n, 11, 42, True)
    == modulo(42 + 11 * 123_456_789_012_345_678_901_234_567_890, n)
}
