import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string

@external(erlang, "erlang", "bxor")
fn xor(a: Int, b: Int) -> Int

pub fn step(n: Int) -> Int {
  let n = xor(n, n * 64) % 16_777_216
  let n = xor(n, n / 32) % 16_777_216
  xor(n, n * 2048) % 16_777_216
}

fn buyer(i, n, previous, key, seen, totals) {
  case i == 2000 {
    True -> #(n, totals)
    False -> {
      let n = step(n)
      let price = n % 10
      let key = key % 6859 * 19 + price - previous + 9
      let fresh = i >= 3 && !set.contains(seen, key)
      let totals = case fresh {
        True ->
          dict.insert(
            totals,
            key,
            result.unwrap(dict.get(totals, key), 0) + price,
          )
        False -> totals
      }
      buyer(
        i + 1,
        n,
        price,
        key,
        case fresh {
          True -> set.insert(seen, key)
          False -> seen
        },
        totals,
      )
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let #(sum, totals) =
    string.split(string.trim(text), "\n")
    |> list.fold(#(0, dict.new()), fn(acc, token) {
      let assert Ok(n) = int.parse(string.trim(token))
      let assert True = n >= 0
      let #(sum, totals) = acc
      let #(n, totals) = buyer(0, n, n % 10, 0, set.new(), totals)
      #(sum + n, totals)
    })
  case part == 1 {
    True -> sum
    False -> dict.values(totals) |> list.fold(0, int.max)
  }
}
