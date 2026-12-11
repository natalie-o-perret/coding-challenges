import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

type Register {
  A
  B
}

type Instruction {
  Hlf(Register)
  Tpl(Register)
  Inc(Register)
  Jmp(Int)
  Jie(Register, Int)
  Jio(Register, Int)
}

fn register(name: String) -> Register {
  case name {
    "a" -> A
    "b" -> B
    _ -> panic as "Invalid register"
  }
}

fn offset(text: String) -> Int {
  let text = case string.starts_with(text, "+") {
    True -> string.drop_start(text, 1)
    False -> text
  }
  let assert Ok(value) = int.parse(text)
  value
}

fn instruction(line: String) -> Instruction {
  let parts =
    line
    |> string.replace(",", " ")
    |> string.replace("\t", " ")
    |> string.trim
    |> string.split(" ")
    |> list.filter(fn(s) { s != "" })
  case parts {
    ["hlf", r] -> Hlf(register(r))
    ["tpl", r] -> Tpl(register(r))
    ["inc", r] -> Inc(register(r))
    ["jmp", n] -> Jmp(offset(n))
    ["jie", r, n] -> Jie(register(r), offset(n))
    ["jio", r, n] -> Jio(register(r), offset(n))
    _ -> panic as "Invalid instruction"
  }
}

fn get(registers: #(Int, Int), r: Register) -> Int {
  case r {
    A -> registers.0
    B -> registers.1
  }
}

fn set(registers: #(Int, Int), r: Register, value: Int) -> #(Int, Int) {
  case r {
    A -> #(value, registers.1)
    B -> #(registers.0, value)
  }
}

fn run(
  program: Dict(Int, Instruction),
  ip: Int,
  registers: #(Int, Int),
) -> #(Int, Int) {
  case dict.get(program, ip) {
    Error(_) -> registers
    Ok(ins) -> {
      let #(step, registers) = case ins {
        Hlf(r) -> #(1, set(registers, r, get(registers, r) / 2))
        Tpl(r) -> #(1, set(registers, r, get(registers, r) * 3))
        Inc(r) -> #(1, set(registers, r, get(registers, r) + 1))
        Jmp(n) -> #(n, registers)
        Jie(r, n) -> #(
          case get(registers, r) % 2 == 0 {
            True -> n
            False -> 1
          },
          registers,
        )
        Jio(r, n) -> #(
          case get(registers, r) == 1 {
            True -> n
            False -> 1
          },
          registers,
        )
      }
      run(program, ip + step, registers)
    }
  }
}

fn execute(source: String, initial: Int) -> #(Int, Int) {
  let assert True = initial >= 0
  let program =
    source
    |> string.split("\n")
    |> list.filter(fn(s) { string.trim(s) != "" })
    |> list.index_map(fn(line, index) { #(index, instruction(line)) })
    |> dict.from_list
  run(program, 0, #(initial, 0))
}

pub fn main() {
  let assert #(2, 0) = execute("inc a\njio a, +2\ntpl a\ninc a\n", 0)
  let assert #(1, 1) =
    execute("inc a\ntpl a\ninc a\nhlf a\njio a, +2\njmp -2\ninc b\n", 0)
  let assert #(0, 1) = execute("jie a, +2\ninc b\ninc b\n", 0)
  let assert #(1, 2) = execute("jie a, +2\ninc b\ninc b\n", 1)
  let assert #(0, 0) = execute("jmp -1\ninc b\n", 0)
  let assert #(0, 2) = execute("jio a, +2\ninc b\ninc b\n", 0)
  let assert #(1, 1) = execute("jio a, +2\ninc b\ninc b\n", 1)
  io.println("Gleam: " <> int.to_string(execute(aoc.read_input(), 0).1))
}
