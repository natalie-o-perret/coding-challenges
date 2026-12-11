import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/order
import gleam/set.{type Set}
import gleam/string

pub type Gate {
  Gate(a: String, op: String, b: String, out: String)
}

type Context {
  Context(
    gates: List(Gate),
    index: Dict(#(String, String, String), Int),
    basic: List(#(Int, Int)),
    width: Int,
    n: Int,
    count: Int,
  )
}

type Pair =
  #(String, String)

type Requirement =
  #(Int, String)

type Alternative =
  #(String, Int, Int, Bool)

type SearchResult =
  #(Result(List(Pair), Nil), Set(List(String)))

fn at(xs: List(a), i: Int) -> a {
  let assert [x, ..] = list.drop(xs, i)
  x
}

fn range(n: Int) -> List(Int) {
  int.range(from: 0, to: n, with: [], run: fn(xs, i) { [i, ..xs] })
  |> list.reverse
}

fn wire(prefix: String, i: Int, width: Int) -> String {
  prefix <> string.pad_start(int.to_string(i), width, "0")
}

fn key(op: String, a: String, b: String) -> #(String, String, String) {
  case string.compare(a, b) {
    order.Gt -> #(op, b, a)
    _ -> #(op, a, b)
  }
}

pub fn parse(source: String) -> #(Dict(String, Int), List(Gate)) {
  let assert [initial, wiring] =
    source
    |> string.replace("\r", "")
    |> string.trim
    |> string.split("\n\n")
  let values =
    initial
    |> string.split("\n")
    |> list.fold(dict.new(), fn(vs, line) {
      let assert [name, bit] = string.split(line, ": ")
      let assert False = dict.has_key(vs, name)
      let assert True = bit == "0" || bit == "1"
      let assert Ok(value) = int.parse(bit)
      dict.insert(vs, name, value)
    })
  let gates =
    wiring
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert [a, op, b, "->", out] = string.split(line, " ")
      let assert True = list.contains(["AND", "OR", "XOR"], op)
      Gate(a, op, b, out)
    })
  let names = list.append(dict.keys(values), list.map(gates, fn(g) { g.out }))
  let assert True = list.length(names) == list.length(list.unique(names))
  let assert True =
    list.all(gates, fn(g) {
      list.contains(names, g.a) && list.contains(names, g.b)
    })
  #(values, gates)
}

fn evaluate_gates(
  values: Dict(String, Int),
  pending: List(Gate),
) -> Dict(String, Int) {
  case pending {
    [] -> values
    _ -> {
      let #(next, rest) =
        list.fold(pending, #(values, []), fn(state, g) {
          let #(vs, waiting) = state
          case dict.get(vs, g.a), dict.get(vs, g.b) {
            Ok(a), Ok(b) -> {
              let bit = case g.op {
                "AND" -> int.bitwise_and(a, b)
                "OR" -> int.bitwise_or(a, b)
                "XOR" -> int.bitwise_exclusive_or(a, b)
                _ -> panic as "invalid operator"
              }
              #(dict.insert(vs, g.out, bit), waiting)
            }
            _, _ -> #(vs, [g, ..waiting])
          }
        })
      let assert True = list.length(rest) < list.length(pending)
        as "cyclic circuit"
      evaluate_gates(next, list.reverse(rest))
    }
  }
}

pub fn evaluate(values: Dict(String, Int), gates: List(Gate)) -> Int {
  let outputs =
    evaluate_gates(values, gates)
    |> dict.to_list
    |> list.filter(fn(pair) { string.starts_with(pair.0, "z") })
    |> list.map(fn(pair) {
      let assert Ok(bit) = int.parse(string.drop_start(pair.0, 1))
      let assert True = bit >= 0
      #(bit, pair.1)
    })
  let assert True =
    list.sort(list.map(outputs, fn(p) { p.0 }), int.compare)
    == range(list.length(outputs))
  list.fold(outputs, 0, fn(sum, p) { sum + int.bitwise_shift_left(p.1, p.0) })
}

fn apply_requirements(
  requirements: List(Requirement),
  outputs: List(String),
  used: Set(String),
  pairs: List(Pair),
  count: Int,
) -> Result(#(List(String), Set(String), List(Pair)), Nil) {
  case requirements {
    [] -> Ok(#(outputs, used, pairs))
    [#(producer, target), ..rest] -> {
      let current = at(outputs, producer)
      case current == target {
        True -> apply_requirements(rest, outputs, used, pairs, count)
        False -> {
          case
            set.contains(used, current)
            || set.contains(used, target)
            || !list.contains(outputs, target)
            || list.length(pairs) >= count
          {
            True -> Error(Nil)
            False -> {
              let trial =
                list.index_map(outputs, fn(name, i) {
                  case i == producer, name == target {
                    True, _ -> target
                    _, True -> current
                    _, _ -> name
                  }
                })
              apply_requirements(
                rest,
                trial,
                used |> set.insert(current) |> set.insert(target),
                [#(current, target), ..pairs],
                count,
              )
            }
          }
        }
      }
    }
  }
}

fn try_options(
  ctx: Context,
  options: List(List(Requirement)),
  outputs: List(String),
  used: Set(String),
  pairs: List(Pair),
  seen: Set(List(String)),
) -> SearchResult {
  case options {
    [] -> #(Error(Nil), seen)
    [requirements, ..rest] -> {
      let trial =
        apply_requirements(requirements, outputs, used, pairs, ctx.count)
      let #(result, next_seen) = case trial {
        Ok(#(next, touched, swaps)) if next != outputs ->
          search(ctx, next, touched, swaps, seen)
        _ -> #(Error(Nil), seen)
      }
      case result {
        Ok(_) -> #(result, next_seen)
        Error(_) -> try_options(ctx, rest, outputs, used, pairs, next_seen)
      }
    }
  }
}

fn backtrack(
  ctx: Context,
  alternatives: List(Alternative),
  requirements: List(Requirement),
  outputs: List(String),
  used: Set(String),
  pairs: List(Pair),
  seen: Set(List(String)),
) -> SearchResult {
  let options =
    list.flat_map(alternatives, fn(alt) {
      let #(op, a, b, paired) = alt
      ctx.gates
      |> list.filter(fn(g) {
        g.op == op
        && list.contains(outputs, g.a)
        && list.contains(outputs, g.b)
        && { !paired || dict.has_key(ctx.index, key("AND", g.a, g.b)) }
      })
      |> list.flat_map(fn(g) {
        [[#(a, g.a), #(b, g.b)], [#(a, g.b), #(b, g.a)]]
      })
    })
  let options = case requirements {
    [] -> options
    _ -> [requirements, ..options]
  }
  try_options(ctx, options, outputs, used, pairs, seen)
}

fn walk(
  ctx: Context,
  bit: Int,
  carry: Int,
  alternatives: List(Alternative),
  outputs: List(String),
  used: Set(String),
  pairs: List(Pair),
  seen: Set(List(String)),
) -> SearchResult {
  case bit == ctx.n {
    True -> {
      case at(outputs, carry) == wire("z", ctx.n, ctx.width) {
        False ->
          backtrack(
            ctx,
            alternatives,
            [#(carry, wire("z", ctx.n, ctx.width))],
            outputs,
            used,
            pairs,
            seen,
          )
        // The entire ripple recurrence matches, proving the adder for every input.
        True ->
          case list.length(pairs) == ctx.count {
            True -> #(Ok(pairs), seen)
            False ->
              backtrack(ctx, alternatives, [], outputs, used, pairs, seen)
          }
      }
    }
    False -> {
      let #(p, g) = at(ctx.basic, bit)
      let alternatives = [#("XOR", p, carry, True), ..alternatives]
      let s =
        dict.get(ctx.index, key("XOR", at(outputs, p), at(outputs, carry)))
      let h =
        dict.get(ctx.index, key("AND", at(outputs, p), at(outputs, carry)))
      case s, h {
        Ok(s), Ok(h) -> {
          case at(outputs, s) == wire("z", bit, ctx.width) {
            False ->
              backtrack(
                ctx,
                alternatives,
                [#(s, wire("z", bit, ctx.width))],
                outputs,
                used,
                pairs,
                seen,
              )
            True -> {
              let alternatives = [#("OR", g, h, False), ..alternatives]
              case
                dict.get(ctx.index, key("OR", at(outputs, g), at(outputs, h)))
              {
                Error(_) ->
                  backtrack(ctx, alternatives, [], outputs, used, pairs, seen)
                Ok(next) ->
                  walk(
                    ctx,
                    bit + 1,
                    next,
                    alternatives,
                    outputs,
                    used,
                    pairs,
                    seen,
                  )
              }
            }
          }
        }
        _, _ -> backtrack(ctx, alternatives, [], outputs, used, pairs, seen)
      }
    }
  }
}

fn search(
  ctx: Context,
  outputs: List(String),
  used: Set(String),
  pairs: List(Pair),
  seen: Set(List(String)),
) -> SearchResult {
  case set.contains(seen, outputs) {
    True -> #(Error(Nil), seen)
    False -> {
      let seen = set.insert(seen, outputs)
      let #(p, carry) = at(ctx.basic, 0)
      case at(outputs, p) == wire("z", 0, ctx.width) {
        False ->
          try_options(
            ctx,
            [[#(p, wire("z", 0, ctx.width))]],
            outputs,
            used,
            pairs,
            seen,
          )
        True -> walk(ctx, 1, carry, [], outputs, used, pairs, seen)
      }
    }
  }
}

pub fn repair(
  values: Dict(String, Int),
  gates: List(Gate),
  pair_count: Int,
) -> String {
  let names = dict.keys(values)
  let xs =
    names
    |> list.filter(string.starts_with(_, "x"))
    |> list.sort(string.compare)
  let ys =
    names
    |> list.filter(string.starts_with(_, "y"))
    |> list.sort(string.compare)
  let n = list.length(xs)
  let assert True = n > 0 && n == list.length(ys)
  let width = string.length(at(xs, 0)) - 1
  let assert True = xs == list.map(range(n), wire("x", _, width))
  let assert True = ys == list.map(range(n), wire("y", _, width))
  let index =
    gates
    |> list.index_map(fn(g, i) { #(key(g.op, g.a, g.b), i) })
    |> dict.from_list
  let assert True = dict.size(index) == list.length(gates)
  let basic =
    list.map(range(n), fn(i) {
      let assert Ok(p) = dict.get(index, key("XOR", at(xs, i), at(ys, i)))
      let assert Ok(g) = dict.get(index, key("AND", at(xs, i), at(ys, i)))
      #(p, g)
    })
  let outputs = list.map(gates, fn(g) { g.out })
  let assert True =
    list.all(range(n + 1), fn(i) { list.contains(outputs, wire("z", i, width)) })
  let assert True = list.count(outputs, string.starts_with(_, "z")) == n + 1
  let ctx = Context(gates, index, basic, width, n, pair_count)
  let #(result, _) = search(ctx, outputs, set.new(), [], set.new())
  let assert Ok(pairs) = result as "no disjoint ripple-adder repair"
  pairs
  |> list.flat_map(fn(p) { [p.0, p.1] })
  |> list.sort(string.compare)
  |> string.join(",")
}

pub fn self_test() {
  let values =
    list.flat_map([#("x", 5), #("y", 6)], fn(p) {
      list.map(range(4), fn(i) {
        #(wire(p.0, i, 2), int.bitwise_and(int.bitwise_shift_right(p.1, i), 1))
      })
    })
    |> dict.from_list
  let gates =
    list.append(
      [Gate("x00", "XOR", "y00", "z00"), Gate("x00", "AND", "y00", "c01")],
      list.flat_map([1, 2, 3], fn(i) {
        let x = wire("x", i, 2)
        let y = wire("y", i, 2)
        let p = wire("p", i, 2)
        let g = wire("g", i, 2)
        let h = wire("h", i, 2)
        let c = wire("c", i, 2)
        let next = case i {
          3 -> "z04"
          _ -> wire("c", i + 1, 2)
        }
        [
          Gate(x, "XOR", y, p),
          Gate(x, "AND", y, g),
          Gate(p, "XOR", c, wire("z", i, 2)),
          Gate(p, "AND", c, h),
          Gate(g, "OR", h, next),
        ]
      }),
    )
  let assert 11 = evaluate(values, gates)
  let assert "" = repair(values, gates, 0)
  let swaps =
    [#("z00", "z01"), #("z02", "z03"), #("p01", "g01"), #("p02", "g02")]
    |> list.flat_map(fn(p) { [p, #(p.1, p.0)] })
    |> dict.from_list
  let broken =
    list.map(gates, fn(g) {
      let out = case dict.get(swaps, g.out) {
        Ok(out) -> out
        _ -> g.out
      }
      Gate(g.a, g.op, g.b, out)
    })
  let assert "g01,g02,p01,p02,z00,z01,z02,z03" = repair(values, broken, 4)
  list.each(range(16), fn(x) {
    list.each(range(16), fn(y) {
      let inputs =
        list.flat_map([#("x", x), #("y", y)], fn(p) {
          list.map(range(4), fn(i) {
            #(
              wire(p.0, i, 2),
              int.bitwise_and(int.bitwise_shift_right(p.1, i), 1),
            )
          })
        })
        |> dict.from_list
      let assert True = evaluate(inputs, gates) == x + y
    })
  })
}
