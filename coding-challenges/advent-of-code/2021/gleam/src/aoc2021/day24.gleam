import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

type Argument {
  Register(Int)
  Literal(Int)
}

type Instruction {
  Input(Int)
  Binary(String, Int, Argument)
}

type Constants =
  #(Int, Int, Int)

fn register(text: String) -> Result(Int, Nil) {
  case text {
    "w" -> Ok(0)
    "x" -> Ok(1)
    "y" -> Ok(2)
    "z" -> Ok(3)
    _ -> Error(Nil)
  }
}

fn parse(text: String) -> List(Instruction) {
  u.lines(text)
  |> list.map(fn(line) {
    case string.split(line, " ") {
      ["inp", a] -> {
        let assert Ok(a) = register(a)
        Input(a)
      }
      [op, a, b] -> {
        let assert True = list.contains(["add", "mul", "div", "mod", "eql"], op)
        let assert Ok(a) = register(a)
        let b = case register(b) {
          Ok(b) -> Register(b)
          Error(_) -> Literal(u.number(b))
        }
        Binary(op, a, b)
      }
      _ -> panic as "Invalid ALU instruction"
    }
  })
}

fn calculate(op: String, x: Int, y: Int) -> Result(Int, Nil) {
  case op {
    "add" -> Ok(x + y)
    "mul" -> Ok(x * y)
    "div" if y != 0 -> Ok(x / y)
    "mod" if x >= 0 && y > 0 -> Ok(x % y)
    "eql" ->
      Ok(case x == y {
        True -> 1
        False -> 0
      })
    _ -> Error(Nil)
  }
}

fn execute(
  program: List(Instruction),
  regs: List(Int),
  digits: List(Int),
) -> Result(List(Int), Nil) {
  case program, digits {
    [], [] -> Ok(regs)
    [], _ -> Error(Nil)
    [Input(a), ..rest], [d, ..digits] if d >= 1 && d <= 9 ->
      execute(rest, u.put(regs, a, d), digits)
    [Input(_), ..], [_, ..] -> Error(Nil)
    [Input(_), ..], [] -> Error(Nil)
    [Binary(op, a, b), ..rest], _ -> {
      let x = u.at(regs, a)
      let y = case b {
        Register(i) -> u.at(regs, i)
        Literal(n) -> n
      }
      use value <- result.try(calculate(op, x, y))
      execute(rest, u.put(regs, a, value), digits)
    }
  }
}

fn input(ins: Instruction) -> Bool {
  case ins {
    Input(_) -> True
    _ -> False
  }
}

fn blocks(
  program: List(Instruction),
  acc: List(List(Instruction)),
) -> List(List(Instruction)) {
  case program {
    [] -> list.reverse(acc)
    [Input(a), ..rest] -> {
      let #(body, rest) = list.split_while(rest, fn(ins) { !input(ins) })
      blocks(rest, [[Input(a), ..body], ..acc])
    }
    _ -> panic as "Expected input block"
  }
}

fn monad_block(a: Int, b: Int, c: Int) -> List(Instruction) {
  [
    Input(0),
    Binary("mul", 1, Literal(0)),
    Binary("add", 1, Register(3)),
    Binary("mod", 1, Literal(26)),
    Binary("div", 3, Literal(a)),
    Binary("add", 1, Literal(b)),
    Binary("eql", 1, Register(0)),
    Binary("eql", 1, Literal(0)),
    Binary("mul", 2, Literal(0)),
    Binary("add", 2, Literal(25)),
    Binary("mul", 2, Register(1)),
    Binary("add", 2, Literal(1)),
    Binary("mul", 3, Register(2)),
    Binary("mul", 2, Literal(0)),
    Binary("add", 2, Register(0)),
    Binary("add", 2, Literal(c)),
    Binary("mul", 2, Register(1)),
    Binary("add", 3, Register(2)),
  ]
}

fn constants(blocks: List(List(Instruction))) -> Result(List(Constants), Nil) {
  list.try_map(blocks, fn(block) {
    case list.length(block) {
      18 ->
        case u.at(block, 4), u.at(block, 5), u.at(block, 15) {
          Binary("div", 3, Literal(a)),
            Binary("add", 1, Literal(b)),
            Binary("add", 2, Literal(c))
          -> {
            case
              block == monad_block(a, b, c)
              && c >= 0
              && c <= 16
              && { a == 1 && b > 9 || a == 26 && b < 0 }
            {
              True -> Ok(#(a, b, c))
              False -> Error(Nil)
            }
          }
          _, _, _ -> Error(Nil)
        }
      _ -> Error(Nil)
    }
  })
}

fn analyse(
  constants: List(Constants),
  maximum: Bool,
  index: Int,
  stack: List(#(Int, Int)),
  digits: List(Int),
) -> Result(List(Int), Nil) {
  case constants, stack {
    [], [] -> Ok(digits)
    [], _ -> Error(Nil)
    [#(1, _, c), ..rest], _ ->
      analyse(rest, maximum, index + 1, [#(index, c), ..stack], digits)
    [#(26, b, _), ..rest], [#(j, c), ..tail] -> {
      let delta = b + c
      let choices = case maximum {
        True -> list.reverse(u.range(1, 9))
        False -> u.range(1, 9)
      }
      use d <- result.try(
        list.find(choices, fn(d) { d + delta >= 1 && d + delta <= 9 }),
      )
      analyse(
        rest,
        maximum,
        index + 1,
        tail,
        digits |> u.put(j, d) |> u.put(index, d + delta),
      )
    }
    _, _ -> Error(Nil)
  }
}

fn fallback(
  blocks: List(List(Instruction)),
  states: Dict(List(Int), Int),
  maximum: Bool,
) -> Int {
  case blocks {
    [] -> {
      let accepted =
        dict.to_list(states)
        |> list.filter(fn(p) { u.at(p.0, 3) == 0 })
        |> list.map(fn(p) { p.1 })
      let assert [first, ..rest] = accepted
      list.fold(rest, first, fn(a, b) {
        case maximum {
          True -> int.max(a, b)
          False -> int.min(a, b)
        }
      })
    }
    [block, ..rest] -> {
      let next =
        dict.fold(states, dict.new(), fn(next, regs, prefix) {
          list.fold(u.range(1, 9), next, fn(next, d) {
            case execute(block, regs, [d]) {
              Error(_) -> next
              Ok(regs) -> {
                let candidate = prefix * 10 + d
                let old = u.get(next, regs, candidate)
                let best = case maximum {
                  True -> int.max(old, candidate)
                  False -> int.min(old, candidate)
                }
                dict.insert(next, regs, best)
              }
            }
          })
        })
      fallback(rest, next, maximum)
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let program = parse(text)
  let maximum = part == 1
  let #(prelude, rest) = list.split_while(program, fn(ins) { !input(ins) })
  let blocks = blocks(rest, [])
  let assert True = blocks != []
  let fast = case prelude {
    [] -> {
      use constants <- result.try(constants(blocks))
      analyse(constants, maximum, 0, [], list.repeat(0, list.length(blocks)))
    }
    _ -> Error(Nil)
  }
  let answer = case fast {
    Ok(digits) -> list.fold(digits, 0, fn(n, d) { n * 10 + d })
    Error(_) -> {
      let assert Ok(initial) = execute(prelude, [0, 0, 0, 0], [])
      fallback(blocks, dict.from_list([#(initial, 0)]), maximum)
    }
  }
  let digits =
    int.to_string(answer) |> string.to_graphemes |> list.map(u.number)
  let assert Ok(final) = execute(program, [0, 0, 0, 0], digits)
  let assert 0 = u.at(final, 3)
  answer
}

pub fn check() {
  let assert Ok([7, 9]) =
    analyse([#(1, 11, 5), #(26, -3, 7)], True, 0, [], [0, 0])
  let assert Ok([1, 3]) =
    analyse([#(1, 11, 5), #(26, -3, 7)], False, 0, [], [0, 0])
  let assert 99 = solve("inp w\ninp x\nmul z 0", 1)
  let assert 11 = solve("inp w\ninp x\nmul z 0", 2)
  let assert Ok([0, -2, 0, 0]) =
    execute(parse("inp x\ndiv x -2"), [0, 0, 0, 0], [5])
  let assert 9 = solve("inp w\nadd x w\nadd x -5\ndiv z x", 1)
  let assert Error(Nil) = execute(parse("inp w"), [0, 0, 0, 0], [0])
}
