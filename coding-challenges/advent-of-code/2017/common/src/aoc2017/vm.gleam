import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

type Operand {
  Register(String)
  Literal(Int)
}

type Instruction {
  Instruction(op: String, x: Operand, y: Operand)
}

@external(erlang, "binary", "bin_to_list")
fn bytes(value: BitArray) -> List(Int)

fn operand(token: String) -> Operand {
  case bytes(<<token:utf8>>) {
    [c] if c >= 97 && c <= 122 -> Register(token)
    _ -> {
      let digits = case
        string.starts_with(token, "+") || string.starts_with(token, "-")
      {
        True -> string.drop_start(token, 1)
        False -> token
      }
      let assert True =
        digits != ""
        && list.all(bytes(<<digits:utf8>>), fn(c) { c >= 48 && c <= 57 })
      let token = case string.starts_with(token, "+") {
        True -> string.drop_start(token, 1)
        False -> token
      }
      let assert Ok(n) = int.parse(token)
      Literal(n)
    }
  }
}

fn parse(source: String) -> List(Instruction) {
  source
  |> string.split("\n")
  |> list.filter(fn(line) { string.trim(line) != "" })
  |> list.map(fn(line) {
    let assert [op, ..args] =
      line
      |> string.replace("\t", " ")
      |> string.replace("\r", " ")
      |> string.split(" ")
      |> list.filter(fn(s) { s != "" })
    let assert True =
      list.contains(
        ["snd", "rcv", "set", "add", "sub", "mul", "mod", "jgz", "jnz"],
        op,
      )
    let #(x, y) = case args, op {
      [x], "snd" | [x], "rcv" -> #(operand(x), Literal(0))
      [x, y], _ if op != "snd" && op != "rcv" -> #(operand(x), operand(y))
      _, _ -> panic as "Invalid instruction arity"
    }
    case list.contains(["set", "add", "sub", "mul", "mod"], op) {
      True -> {
        let assert Register(_) = x
        Nil
      }
      False -> Nil
    }
    Instruction(op, x, y)
  })
}

fn indexed(program: List(Instruction)) -> Dict(Int, Instruction) {
  program |> list.index_map(fn(ins, i) { #(i, ins) }) |> dict.from_list
}

fn value(registers: Dict(String, Int), arg: Operand) -> Int {
  case arg {
    Register(r) -> dict.get(registers, r) |> result.unwrap(0)
    Literal(n) -> n
  }
}

fn store(
  registers: Dict(String, Int),
  arg: Operand,
  n: Int,
) -> Dict(String, Int) {
  let assert Register(r) = arg
  dict.insert(registers, r, n)
}

fn advance(
  ins: Instruction,
  registers: Dict(String, Int),
  ip: Int,
) -> #(Dict(String, Int), Int) {
  let a = value(registers, ins.x)
  let b = value(registers, ins.y)
  case ins.op {
    "set" -> #(store(registers, ins.x, b), ip + 1)
    "add" -> #(store(registers, ins.x, a + b), ip + 1)
    "sub" -> #(store(registers, ins.x, a - b), ip + 1)
    "mul" -> #(store(registers, ins.x, a * b), ip + 1)
    "mod" -> {
      let assert True = b != 0
      #(store(registers, ins.x, a % b), ip + 1)
    }
    "jgz" -> #(
      registers,
      ip
        + case a > 0 {
        True -> b
        False -> 1
      },
    )
    "jnz" -> #(
      registers,
      ip
        + case a != 0 {
        True -> b
        False -> 1
      },
    )
    _ -> panic as "Unexpected message instruction"
  }
}

fn sound_loop(
  program: Dict(Int, Instruction),
  registers: Dict(String, Int),
  ip: Int,
  sound: Result(Int, Nil),
) -> Int {
  let assert Ok(ins) = dict.get(program, ip)
    as "Program terminated without recovery"
  case ins.op {
    "snd" -> sound_loop(program, registers, ip + 1, Ok(value(registers, ins.x)))
    "rcv" ->
      case value(registers, ins.x) != 0 {
        True -> {
          let assert Ok(n) = sound as "Recovery before sound"
          n
        }
        False -> sound_loop(program, registers, ip + 1, sound)
      }
    _ -> {
      let #(registers, ip) = advance(ins, registers, ip)
      sound_loop(program, registers, ip, sound)
    }
  }
}

pub fn recover(source: String) -> Int {
  sound_loop(indexed(parse(source)), dict.new(), 0, Error(Nil))
}

type Queue {
  Queue(front: List(Int), back: List(Int))
}

fn pop(queue: Queue) -> Result(#(Int, Queue), Nil) {
  case queue {
    Queue([n, ..rest], back) -> Ok(#(n, Queue(rest, back)))
    Queue([], []) -> Error(Nil)
    Queue([], back) -> pop(Queue(list.reverse(back), []))
  }
}

type Process {
  Process(ip: Int, registers: Dict(String, Int), queue: Queue, sent: Int)
}

fn deliver(process: Process, message: Result(Int, Nil)) -> Process {
  case message {
    Error(_) -> process
    Ok(n) ->
      Process(
        ..process,
        queue: Queue(process.queue.front, [n, ..process.queue.back]),
      )
  }
}

fn step(
  program: Dict(Int, Instruction),
  process: Process,
) -> #(Process, Result(Int, Nil), Bool) {
  case dict.get(program, process.ip) {
    Error(_) -> #(process, Error(Nil), False)
    Ok(ins) ->
      case ins.op {
        "snd" -> #(
          Process(..process, ip: process.ip + 1, sent: process.sent + 1),
          Ok(value(process.registers, ins.x)),
          True,
        )
        "rcv" ->
          case pop(process.queue) {
            Error(_) -> #(process, Error(Nil), False)
            Ok(#(n, queue)) -> #(
              Process(
                ..process,
                ip: process.ip + 1,
                registers: store(process.registers, ins.x, n),
                queue: queue,
              ),
              Error(Nil),
              True,
            )
          }
        _ -> {
          let #(registers, ip) = advance(ins, process.registers, process.ip)
          #(Process(..process, registers: registers, ip: ip), Error(Nil), True)
        }
      }
  }
}

fn duet_loop(
  program: Dict(Int, Instruction),
  first: Process,
  second: Process,
) -> Int {
  let #(first, message, progress0) = step(program, first)
  let second = deliver(second, message)
  let #(second, message, progress1) = step(program, second)
  let first = deliver(first, message)
  case progress0 || progress1 {
    True -> duet_loop(program, first, second)
    False -> second.sent
  }
}

pub fn duet(source: String) -> Int {
  let program = parse(source)
  let assert True =
    list.all(program, fn(ins) {
      case ins.op, ins.x {
        "rcv", Literal(_) -> False
        _, _ -> True
      }
    })
    as "Receive destination must be a register"
  let process = fn(p) {
    Process(0, dict.from_list([#("p", p)]), Queue([], []), 0)
  }
  duet_loop(indexed(program), process(0), process(1))
}

fn execute_loop(
  program: Dict(Int, Instruction),
  registers: Dict(String, Int),
  ip: Int,
  count: Int,
) -> #(Int, Int) {
  case dict.get(program, ip) {
    Error(_) -> #(count, dict.get(registers, "h") |> result.unwrap(0))
    Ok(ins) -> {
      let #(registers, ip) = advance(ins, registers, ip)
      let count =
        count
        + case ins.op == "mul" {
          True -> 1
          False -> 0
        }
      execute_loop(program, registers, ip, count)
    }
  }
}

fn execute(program: List(Instruction), initial: Int) -> #(Int, Int) {
  let assert True =
    list.all(program, fn(ins) { ins.op != "snd" && ins.op != "rcv" })
  execute_loop(indexed(program), dict.from_list([#("a", initial)]), 0, 0)
}

pub fn mul_count(source: String) -> Int {
  execute(parse(source), 0).0
}

const template = "set b 0
set c b
jnz a 2
jnz 1 5
mul b 0
sub b 0
set c b
sub c 0
set f 1
set d 2
set e 2
set g d
mul g e
sub g b
jnz g 2
set f 0
sub e -1
set g e
sub g b
jnz g -8
sub d -1
set g d
sub g b
jnz g -13
jnz f 2
sub h -1
set g b
sub g c
jnz g 2
jnz 1 3
sub b 0
jnz 1 -23"

fn composite(n: Int, d: Int) -> Bool {
  case d > n / d {
    True -> False
    False ->
      case n % d == 0 {
        True -> True
        False -> composite(n, d + 1)
      }
  }
}

fn count_composites(n: Int, end: Int, step: Int, total: Int) -> Int {
  let total =
    total
    + case composite(n, 2) {
      True -> 1
      False -> 0
    }
  case n == end {
    True -> total
    False -> count_composites(n + step, end, step, total)
  }
}

fn literal(program: List(Instruction), i: Int) -> Int {
  let assert Ok(Instruction(_, _, Literal(n))) =
    program |> list.drop(i) |> list.first
  n
}

pub fn coprocessor(source: String) -> Int {
  let program = parse(source)
  let expected = parse(template)
  let matches =
    list.length(program) == list.length(expected)
    && {
      list.zip(program, expected)
      |> list.index_map(fn(pair, i) {
        let #(ins, check) = pair
        ins.op == check.op
        && ins.x == check.x
        && case list.contains([0, 4, 5, 7, 30], i) {
          True ->
            case ins.y {
              Literal(_) -> True
              _ -> False
            }
          False -> ins.y == check.y
        }
      })
      |> list.all(fn(b) { b })
    }
  case matches {
    False -> execute(program, 1).1
    True -> {
      let start =
        literal(program, 0) * literal(program, 4) - literal(program, 5)
      let end = start - literal(program, 7)
      let step = 0 - literal(program, 30)
      // The entire template and terminating bounds prove the factor-loop rewrite.
      case
        start >= 3 && end >= start && step > 0 && { end - start } % step == 0
      {
        True -> count_composites(start, end, step, 0)
        False -> execute(program, 1).1
      }
    }
  }
}
