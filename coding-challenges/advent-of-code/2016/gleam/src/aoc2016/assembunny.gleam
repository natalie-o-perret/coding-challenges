import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

type Operand {
  Reg(Int)
  Lit(Int)
}

type Instruction {
  Cpy(Operand, Operand)
  Inc(Operand)
  Dec(Operand)
  Jnz(Operand, Operand)
  Tgl(Operand)
  Out(Operand)
}

type Registers =
  #(Int, Int, Int, Int)

type Seen =
  Dict(#(Int, Registers, List(Instruction), Int), Int)

fn operand(text: String) -> Operand {
  case text {
    "a" -> Reg(0)
    "b" -> Reg(1)
    "c" -> Reg(2)
    "d" -> Reg(3)
    _ -> {
      let assert Ok(n) = int.parse(text) as "Invalid operand"
      Lit(n)
    }
  }
}

fn parse(text: String) -> List(Instruction) {
  let code =
    text
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(line) { line != "" })
    |> list.map(fn(line) {
      let words =
        line
        |> string.replace("\t", " ")
        |> string.split(" ")
        |> list.filter(fn(word) { word != "" })
      case words {
        ["cpy", x, y] -> Cpy(operand(x), operand(y))
        ["inc", x] -> Inc(operand(x))
        ["dec", x] -> Dec(operand(x))
        ["jnz", x, y] -> Jnz(operand(x), operand(y))
        ["tgl", x] -> Tgl(operand(x))
        ["out", x] -> Out(operand(x))
        _ -> panic as "Invalid instruction"
      }
    })
  let assert False = list.is_empty(code) as "Empty program"
  code
}

fn value(registers: Registers, x: Operand) -> Int {
  case x {
    Reg(0) -> registers.0
    Reg(1) -> registers.1
    Reg(2) -> registers.2
    Reg(3) -> registers.3
    Lit(n) -> n
    _ -> panic as "Invalid register"
  }
}

fn put(registers: Registers, index: Int, n: Int) -> Registers {
  case index {
    0 -> #(n, registers.1, registers.2, registers.3)
    1 -> #(registers.0, n, registers.2, registers.3)
    2 -> #(registers.0, registers.1, n, registers.3)
    3 -> #(registers.0, registers.1, registers.2, n)
    _ -> panic as "Invalid register"
  }
}

fn toggle(instruction: Instruction) -> Instruction {
  case instruction {
    Inc(x) -> Dec(x)
    Dec(x) | Tgl(x) | Out(x) -> Inc(x)
    Jnz(x, y) -> Cpy(x, y)
    Cpy(x, y) -> Jnz(x, y)
  }
}

fn optimise(
  code: List(Instruction),
  r: Registers,
) -> Option(#(Registers, Int)) {
  case code {
    [
      Cpy(source, Reg(temp)),
      Inc(Reg(target)),
      Dec(Reg(counter)),
      Jnz(Reg(check), Lit(-2)),
      Dec(Reg(outer)),
      Jnz(Reg(check_outer), Lit(-5)),
      ..
    ]
      if temp == counter
      && check == counter
      && outer == check_outer
      && target != counter
      && target != outer
      && counter != outer
    -> {
      let x = value(r, source)
      let y = value(r, Reg(outer))
      case
        source != Reg(target)
        && source != Reg(counter)
        && source != Reg(outer)
        && x > 0
        && y > 0
      {
        True -> {
          // Recheck the live code and independent positive counters before skipping it.
          let next = r |> put(target, value(r, Reg(target)) + x * y)
          Some(#(next |> put(counter, 0) |> put(outer, 0), 6))
        }
        False -> add_loop(code, r)
      }
    }
    _ -> add_loop(code, r)
  }
}

fn add_loop(
  code: List(Instruction),
  r: Registers,
) -> Option(#(Registers, Int)) {
  case code {
    [Inc(Reg(target)), Dec(Reg(counter)), Jnz(Reg(check), Lit(-2)), ..]
      if target != counter && counter == check
    -> {
      let n = value(r, Reg(counter))
      case n > 0 {
        True -> {
          let next = r |> put(target, value(r, Reg(target)) + n)
          Some(#(put(next, counter, 0), 3))
        }
        False -> None
      }
    }
    _ -> None
  }
}

fn step(
  code: List(Instruction),
  r: Registers,
  ip: Int,
  expected: Int,
  emitted: Int,
  seen: Seen,
  clock: Bool,
  fast: Bool,
) -> #(Int, Bool) {
  case ip < 0 || ip >= list.length(code) {
    True -> #(r.0, False)
    False -> {
      let state = #(ip, r, code, expected)
      case clock, dict.get(seen, state) {
        True, Ok(previous) -> #(r.0, emitted > previous)
        _, _ -> {
          let seen = case clock {
            True -> dict.insert(seen, state, emitted)
            False -> seen
          }
          let tail = list.drop(code, ip)
          let skip = case fast {
            True -> optimise(tail, r)
            False -> None
          }
          case skip {
            Some(#(next, offset)) ->
              step(
                code,
                next,
                ip + offset,
                expected,
                emitted,
                seen,
                clock,
                fast,
              )
            None -> {
              let assert [instruction, ..] = tail
              case instruction {
                Cpy(x, Reg(j)) ->
                  step(
                    code,
                    put(r, j, value(r, x)),
                    ip + 1,
                    expected,
                    emitted,
                    seen,
                    clock,
                    fast,
                  )
                Inc(Reg(j)) ->
                  step(
                    code,
                    put(r, j, value(r, Reg(j)) + 1),
                    ip + 1,
                    expected,
                    emitted,
                    seen,
                    clock,
                    fast,
                  )
                Dec(Reg(j)) ->
                  step(
                    code,
                    put(r, j, value(r, Reg(j)) - 1),
                    ip + 1,
                    expected,
                    emitted,
                    seen,
                    clock,
                    fast,
                  )
                Jnz(x, y) -> {
                  let offset = case value(r, x) == 0 {
                    True -> 1
                    False -> value(r, y)
                  }
                  step(
                    code,
                    r,
                    ip + offset,
                    expected,
                    emitted,
                    seen,
                    clock,
                    fast,
                  )
                }
                Tgl(x) -> {
                  let target = ip + value(r, x)
                  let code =
                    list.index_map(code, fn(i, index) {
                      case index == target {
                        True -> toggle(i)
                        False -> i
                      }
                    })
                  step(code, r, ip + 1, expected, emitted, seen, clock, fast)
                }
                Out(x) if clock -> {
                  case value(r, x) == expected {
                    True ->
                      step(
                        code,
                        r,
                        ip + 1,
                        1 - expected,
                        emitted + 1,
                        seen,
                        clock,
                        fast,
                      )
                    False -> #(r.0, False)
                  }
                }
                _ -> step(code, r, ip + 1, expected, emitted, seen, clock, fast)
              }
            }
          }
        }
      }
    }
  }
}

fn execute(
  text: String,
  a: Int,
  c: Int,
  clock: Bool,
  fast: Bool,
) -> #(Int, Bool) {
  step(parse(text), #(a, 0, c, 0), 0, 0, 0, dict.new(), clock, fast)
}

pub fn run(text: String, initial_a: Int, initial_c: Int) -> Int {
  execute(text, initial_a, initial_c, False, True).0
}

pub fn solve(text: String, initial_c: Int) -> Int {
  run(text, 0, initial_c)
}

pub fn is_clock(text: String, seed: Int) -> Bool {
  execute(text, seed, 0, True, True).1
}

pub fn clock_seed(text: String) -> Int {
  find_seed(text, 1)
}

fn find_seed(text: String, seed: Int) -> Int {
  case is_clock(text, seed) {
    True -> seed
    False -> find_seed(text, seed + 1)
  }
}

pub fn self_test() {
  let assert 42 = solve("cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0)
  let assert 3 =
    run("cpy 2 a\ntgl a\ntgl a\ntgl a\ncpy 1 a\ndec a\ndec a", 0, 0)
  let assert 1 = run("cpy 1 2\ninc 2\ninc a", 0, 0)
  let assert 2 =
    run(
      "inc a\ntgl 9223372036854775807\ninc a\njnz 1 9223372036854775807",
      0,
      0,
    )
  list.each(
    [
      "cpy 3 b\ncpy 2 d\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5",
      "cpy 2 b\ncpy 2 d\ncpy b c\ninc b\ndec c\njnz c -2\ndec d\njnz d -5\ncpy b a",
      "cpy 3 b\ncpy 2 d\ntgl 2\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5",
    ],
    fn(code) {
      let assert True =
        execute(code, 0, 0, False, True).0
        == execute(code, 0, 0, False, False).0
    },
  )
  let assert True = is_clock("out 0\nout 1\njnz 1 -2", 1)
  let assert False = is_clock("out 0\nout 1", 1)
  let assert False = is_clock("out 0\nout 1\ntgl -2\njnz 1 -3", 1)
  let assert False = is_clock("jnz 1 0", 1)
  let assert False =
    is_clock("cpy 100 b\nout 0\nout 1\ndec b\njnz b -3\nout 0\nout 0", 1)
  let assert 1 = clock_seed("dec a\nout a\ninc a\nout a\njnz 1 -4")
  let assert 1 = clock_seed("out 0\nout 1\njnz 1 -2")
}
