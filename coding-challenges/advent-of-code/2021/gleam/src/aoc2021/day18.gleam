import aoc2021/util as u
import gleam/int
import gleam/list
import gleam/string

type Flat =
  List(#(Int, Int))

fn node(chars: List(String), depth: Int) -> #(Flat, List(String)) {
  case chars {
    ["[", ..rest] -> {
      let #(left, rest) = node(rest, depth + 1)
      let assert [",", ..rest] = rest
      let #(right, rest) = node(rest, depth + 1)
      let assert ["]", ..rest] = rest
      #(list.append(left, right), rest)
    }
    _ -> {
      let #(digits, rest) =
        list.split_while(chars, fn(c) { u.matches(c, "[0-9]") })
      let assert True = digits != []
      #([#(u.number(string.join(digits, "")), depth)], rest)
    }
  }
}

fn parse(text: String) -> Flat {
  let #(flat, rest) = node(string.to_graphemes(text), 0)
  let assert [] = rest
  flat
}

fn explode(xs: Flat, before: Flat) -> Result(Flat, Nil) {
  case xs {
    [#(a, d), #(b, e), ..rest] if d > 4 && d == e -> {
      let before = case before {
        [] -> []
        [#(n, dep), ..tail] -> [#(n + a, dep), ..tail]
      }
      let rest = case rest {
        [] -> []
        [#(n, dep), ..tail] -> [#(n + b, dep), ..tail]
      }
      Ok(list.append(list.reverse(before), [#(0, d - 1), ..rest]))
    }
    [x, ..rest] -> explode(rest, [x, ..before])
    [] -> Error(Nil)
  }
}

fn split(xs: Flat, before: Flat) -> Result(Flat, Nil) {
  case xs {
    [#(n, d), ..rest] if n >= 10 ->
      Ok(
        list.append(list.reverse(before), [
          #(n / 2, d + 1),
          #(n - n / 2, d + 1),
          ..rest
        ]),
      )
    [x, ..rest] -> split(rest, [x, ..before])
    [] -> Error(Nil)
  }
}

fn reduce(flat: Flat) -> Flat {
  case explode(flat, []) {
    Ok(next) -> reduce(next)
    Error(_) ->
      case split(flat, []) {
        Ok(next) -> reduce(next)
        Error(_) -> flat
      }
  }
}

fn add(a: Flat, b: Flat) -> Flat {
  list.append(a, b) |> list.map(fn(x) { #(x.0, x.1 + 1) }) |> reduce
}

fn collapse(stack: Flat) -> Flat {
  case stack {
    [#(b, d), #(a, e), ..rest] if d == e ->
      collapse([#(3 * a + 2 * b, d - 1), ..rest])
    _ -> stack
  }
}

fn magnitude(flat: Flat) -> Int {
  let assert [#(n, 0)] =
    list.fold(flat, [], fn(stack, x) { collapse([x, ..stack]) })
  n
}

pub fn solve(text: String, part: Int) -> Int {
  let numbers = u.lines(text) |> list.map(parse)
  case part {
    1 -> {
      let assert [first, ..rest] = numbers
      list.fold(rest, first, add) |> magnitude
    }
    _ -> {
      let assert True = list.length(numbers) >= 2
      let indexed = list.index_map(numbers, fn(n, i) { #(i, n) })
      list.fold(indexed, 0, fn(best, a) {
        list.fold(indexed, best, fn(best, b) {
          case a.0 == b.0 {
            True -> best
            False -> int.max(best, magnitude(add(a.1, b.1)))
          }
        })
      })
    }
  }
}

pub fn check() {
  let assert 143 = magnitude(parse("[[1,2],[[3,4],5]]"))
  let assert True =
    reduce(parse("[[[[[9,8],1],2],3],4]")) == parse("[[[[0,9],2],3],4]")
  let assert 445 = solve("[1,1]\n[2,2]\n[3,3]\n[4,4]", 1)
}
