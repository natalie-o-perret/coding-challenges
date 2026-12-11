import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string

fn natural(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_graphemes(s), fn(c) {
      string.contains("0123456789", c)
    })
  let assert Ok(n) = int.parse(s)
  let assert True = n > 0
  n
}

pub fn solve(source: String, part: Int) -> Int {
  let values =
    source
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(s) { natural(string.trim(s)) })
    |> list.sort(int.compare)
  let assert True = list.length(values) == list.length(list.unique(values))
  let assert Ok(last) = list.last(values)
  let chain = list.append(values, [last + 3])
  let #(_, ones, threes) =
    list.fold(chain, #(0, 0, 0), fn(state, n) {
      let #(previous, ones, threes) = state
      let d = n - previous
      let assert True = d >= 1 && d <= 3
      #(
        n,
        ones
          + case d {
          1 -> 1
          _ -> 0
        },
        threes
          + case d {
          3 -> 1
          _ -> 0
        },
      )
    })
  case part {
    1 -> ones * threes
    _ -> {
      let ways =
        list.fold(chain, dict.from_list([#(0, 1)]), fn(ways, n) {
          let count =
            list.fold([1, 2, 3], 0, fn(total, d) {
              total + result.unwrap(dict.get(ways, n - d), 0)
            })
          dict.insert(ways, n, count)
        })
      let assert Ok(answer) = dict.get(ways, last + 3)
      answer
    }
  }
}

pub fn check() {
  let s = "16\n10\n15\n5\n1\n11\n7\n19\n6\n12\n4"
  let assert 35 = solve(s, 1)
  let assert 8 = solve(s, 2)
  let assert 1 = solve("3", 2)
}
