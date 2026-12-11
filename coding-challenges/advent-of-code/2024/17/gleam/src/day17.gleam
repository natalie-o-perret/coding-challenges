import gleam/int
import gleam/list
import gleam/set
import gleam/string

@external(erlang, "erlang", "bxor")
fn xor(a: Int, b: Int) -> Int

@external(erlang, "erlang", "bsr")
fn shr(a: Int, b: Int) -> Int

@external(erlang, "erlang", "bsl")
fn shl(a: Int, b: Int) -> Int

fn execute(p, ip, a, b, c, cap, output, seen) {
  case ip >= list.length(p) {
    True -> Ok(list.reverse(output))
    False ->
      case
        set.contains(seen, #(ip, a, b, c))
        || { cap >= 0 && list.length(output) > cap }
      {
        True -> Error(Nil)
        False -> {
          let assert Ok(op) = list.first(list.drop(p, ip))
          let assert Ok(v) = list.first(list.drop(p, ip + 1))
          let assert False = list.contains([0, 2, 5, 6, 7], op) && v == 7
          let combo = case v {
            4 -> a
            5 -> b
            6 -> c
            _ -> v
          }
          let seen = set.insert(seen, #(ip, a, b, c))
          case op {
            0 -> execute(p, ip + 2, shr(a, combo), b, c, cap, output, seen)
            1 -> execute(p, ip + 2, a, xor(b, v), c, cap, output, seen)
            2 -> execute(p, ip + 2, a, combo % 8, c, cap, output, seen)
            3 ->
              execute(
                p,
                case a == 0 {
                  True -> ip + 2
                  False -> v
                },
                a,
                b,
                c,
                cap,
                output,
                seen,
              )
            4 -> execute(p, ip + 2, a, xor(b, c), c, cap, output, seen)
            5 -> execute(p, ip + 2, a, b, c, cap, [combo % 8, ..output], seen)
            6 -> execute(p, ip + 2, a, shr(a, combo), c, cap, output, seen)
            7 -> execute(p, ip + 2, a, b, shr(a, combo), cap, output, seen)
            _ -> panic as "Invalid opcode"
          }
        }
      }
  }
}

pub fn run(
  p: List(Int),
  a: Int,
  b: Int,
  c: Int,
  cap: Int,
) -> Result(List(Int), Nil) {
  execute(p, 0, a, b, c, cap, [], set.new())
}

fn body(p, b, c, shift, shifts, outputs) {
  case p {
    [] ->
      case shifts == 1 && outputs == 1 {
        True -> shift
        False -> 0
      }
    [op, v, ..rest] -> {
      let invalid =
        op == 3
        || {
          list.contains([0, 2, 5, 6, 7], op) && { v == 5 && !b || v == 6 && !c }
        }
        || { op == 1 && !b }
        || { op == 4 && !{ b && c } }
        || { op == 0 && !list.contains([1, 2, 3], v) }
      case invalid {
        True -> 0
        False ->
          body(
            rest,
            b || list.contains([1, 2, 4, 6], op),
            c || op == 7,
            case op == 0 {
              True -> v
              False -> shift
            },
            shifts
              + case op == 0 {
              True -> 1
              False -> 0
            },
            outputs
              + case op == 5 {
              True -> 1
              False -> 0
            },
          )
      }
    }
    _ -> 0
  }
}

pub fn loop_shift(p: List(Int)) -> Int {
  case list.drop(p, list.length(p) - 2) == [3, 0] {
    True -> body(list.take(p, list.length(p) - 2), False, False, 0, 0, 0)
    False -> 0
  }
}

fn reverse_search(p, b, c, shift, i, candidates) {
  case i < 0 {
    True -> candidates
    False -> {
      // A loses shift bits and B/C have no incoming reads, so upper chunks reproduce suffixes.
      let next =
        list.flat_map(candidates, fn(high) {
          int.range(0, shl(1, shift), [], fn(acc, low) {
            let a = shl(high, shift) + low
            case run(p, a, b, c, list.length(p) - i) == Ok(list.drop(p, i)) {
              True -> [a, ..acc]
              False -> acc
            }
          })
        })
      let assert [_, ..] = next as "No quine"
      reverse_search(p, b, c, shift, i - 1, next)
    }
  }
}

fn exhaustive(p, b, c, a) {
  // shortcut: unusual loops use exhaustive search, add symbolic execution if needed for speed.
  case run(p, a, b, c, list.length(p)) == Ok(p) {
    True -> a
    False -> exhaustive(p, b, c, a + 1)
  }
}

pub fn quine(p: List(Int), b: Int, c: Int) -> Int {
  let shift = loop_shift(p)
  let answer = case shift > 0 {
    True -> {
      let assert [first, ..rest] =
        reverse_search(p, b, c, shift, list.length(p) - 1, [0])
      list.fold(rest, first, int.min)
    }
    False -> exhaustive(p, b, c, 1)
  }
  let assert True = run(p, answer, b, c, list.length(p)) == Ok(p)
  answer
}

fn register(line, name) {
  let assert [label, value] = string.split(line, ": ")
  let assert True = label == name
  let assert Ok(n) = int.parse(value)
  let assert True = n >= 0
  n
}

fn valid(p) {
  case p {
    [] -> True
    [op, v, ..rest] ->
      !{ list.contains([0, 2, 5, 6, 7], op) && v == 7 } && valid(rest)
    _ -> False
  }
}

pub fn solve(text: String, part: Int) -> String {
  let assert [a, b, c, program] =
    string.split(string.trim(text), "\n")
    |> list.map(string.trim)
    |> list.filter(fn(l) { l != "" })
  let a = register(a, "Register A")
  let b = register(b, "Register B")
  let c = register(c, "Register C")
  let assert ["Program", code] = string.split(program, ": ")
  let p =
    string.split(code, ",")
    |> list.map(fn(v) {
      let assert Ok(v) = int.parse(v)
      let assert True = v >= 0 && v <= 7
      v
    })
  let assert True = valid(p)
  case part == 2 {
    True -> quine(p, b, c) |> int.to_string
    False -> {
      let assert Ok(output) = run(p, a, b, c, -1) as "Non-terminating program"
      output |> list.map(int.to_string) |> string.join(",")
    }
  }
}
