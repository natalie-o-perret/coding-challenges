import aoc
import gleam/int
import gleam/io
import gleam/string

fn power(n: Int, base: Int, p: Int) -> Int {
  case p <= n / base {
    True -> power(n, base, p * base)
    False -> p
  }
}

fn solve(n: Int) -> #(Int, Int) {
  let assert True = n > 0
  let p = power(n, 2, 1)
  let q = power(n, 3, 1)
  #(2 * { n - p } + 1, case n == q, n <= 2 * q {
    True, _ -> n
    _, True -> n - q
    _, _ -> 2 * n - 3 * q
  })
}

pub fn main() {
  let assert #(3, 2) = solve(5)
  let assert #(1, 1) = solve(1)
  let assert Ok(n) = int.parse(string.trim(aoc.read_input()))
  io.println("Gleam: " <> int.to_string(solve(n).1))
}
