import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

fn range(lo: Int, hi: Int) -> List(Int) {
  int.range(lo, hi + 1, [], fn(acc, i) { [i, ..acc] }) |> list.reverse
}

fn valid(text: String) -> Bool {
  text |> string.to_graphemes |> list.all(fn(c) { c == "." || c == "#" })
}

fn mask(text: String) -> Int {
  text
  |> string.to_graphemes
  |> list.fold(0, fn(n, c) {
    n
    * 2
    + case c {
      "#" -> 1
      _ -> 0
    }
  })
}

pub fn parse(text: String) -> #(Dict(Int, Nil), Dict(Int, Nil)) {
  let assert [first, ..rest] = string.split(string.trim(text), "\n")
  let assert True = string.starts_with(first, "initial state: ")
  let initial = string.drop_start(first, 15)
  let assert True = initial != "" && valid(initial)
  let state =
    initial
    |> string.to_graphemes
    |> list.index_map(fn(c, i) { #(i, c) })
    |> list.filter_map(fn(p) {
      case p {
        #(i, "#") -> Ok(#(i, Nil))
        _ -> Error(Nil)
      }
    })
    |> dict.from_list
  let #(rules, _) =
    rest
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
    |> list.fold(#(dict.new(), dict.new()), fn(acc, line) {
      let #(rules, seen) = acc
      let assert Ok(#(pattern, result)) = string.split_once(line, " => ")
      let assert True =
        string.length(pattern) == 5
        && valid(pattern)
        && { result == "." || result == "#" }
      let key = mask(pattern)
      let assert False = dict.has_key(seen, key)
      let rules = case result {
        "#" -> dict.insert(rules, key, Nil)
        _ -> rules
      }
      #(rules, dict.insert(seen, key, Nil))
    })
  let assert False = dict.has_key(rules, 0) as "Infinite plant background"
  #(state, rules)
}

fn generations(
  state: Dict(Int, Nil),
  rules: Dict(Int, Nil),
  target: Int,
  generation: Int,
  seen: Dict(List(Int), #(Int, Int)),
) -> Int {
  case generation >= target || dict.size(state) == 0 {
    True -> state |> dict.keys |> list.fold(0, fn(a, b) { a + b })
    False -> {
      let xs = state |> dict.keys |> list.sort(int.compare)
      let assert [origin, ..] = xs
      let assert Ok(last) = list.last(xs)
      let shape = list.map(xs, fn(x) { x - origin })
      let old = case dict.get(seen, shape) {
        Ok(old) -> old
        Error(_) -> #(generation, origin)
      }
      let #(old_gen, old_origin) = old
      let count = case generation == old_gen {
        True -> 0
        False -> { target - generation } / { generation - old_gen }
      }
      case count > 0 {
        True -> {
          let moved =
            xs
            |> list.map(fn(x) { #(x + count * { origin - old_origin }, Nil) })
            |> dict.from_list
          generations(
            moved,
            rules,
            target,
            generation + count * { generation - old_gen },
            dict.new(),
          )
        }
        False -> {
          let next =
            range(origin - 2, last + 2)
            |> list.filter(fn(i) {
              let key =
                range(-2, 2)
                |> list.fold(0, fn(n, d) {
                  n
                  * 2
                  + case dict.has_key(state, i + d) {
                    True -> 1
                    False -> 0
                  }
                })
              dict.has_key(rules, key)
            })
            |> list.map(fn(x) { #(x, Nil) })
            |> dict.from_list
          generations(
            next,
            rules,
            target,
            generation + 1,
            dict.insert(seen, shape, #(generation, origin)),
          )
        }
      }
    }
  }
}

pub fn grow(state: Dict(Int, Nil), rules: Dict(Int, Nil), target: Int) -> Int {
  generations(state, rules, target, 0, dict.new())
}

pub fn checks() {
  let state = dict.from_list([#(0, Nil)])
  let periodic = dict.from_list([#(2, Nil), #(4, Nil), #(6, Nil)])
  let assert -10 = grow(state, periodic, 20)
  let assert -25_000_000_000 = grow(state, periodic, 50_000_000_000)
  let assert 50_000_000_000 =
    grow(state, dict.from_list([#(8, Nil)]), 50_000_000_000)
  let assert -50_000_000_000 =
    grow(state, dict.from_list([#(2, Nil)]), 50_000_000_000)
  let assert 0 = grow(state, dict.new(), 20)
}
