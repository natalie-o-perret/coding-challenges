import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

pub type Event {
  Output(Int)
  Blocked
  Halted
  Running
}

pub type Vm {
  Vm(
    memory: Dict(Int, Int),
    ip: Int,
    base: Int,
    inputs: List(Int),
    halted: Bool,
  )
}

pub fn parse(source: String) -> List(Int) {
  source
  |> string.trim
  |> string.split(",")
  |> list.map(fn(word) {
    let assert Ok(value) = int.parse(string.trim(word))
    value
  })
}

pub fn new(program: List(Int)) -> Vm {
  let #(memory, _) =
    list.fold(program, #(dict.new(), 0), fn(state, value) {
      let #(memory, index) = state
      #(dict.insert(memory, index, value), index + 1)
    })
  Vm(memory, 0, 0, [], False)
}

pub fn enqueue(vm: Vm, values: List(Int)) -> Vm {
  Vm(..vm, inputs: list.append(vm.inputs, values))
}

pub fn read(vm: Vm, address: Int) -> Int {
  let assert True = address >= 0
  case dict.get(vm.memory, address) {
    Ok(value) -> value
    Error(_) -> 0
  }
}

pub fn write(vm: Vm, address: Int, value: Int) -> Vm {
  let assert True = address >= 0
  Vm(..vm, memory: dict.insert(vm.memory, address, value))
}

fn address(vm: Vm, instruction: Int, offset: Int, writing: Bool) -> Int {
  let divisor = case offset {
    1 -> 100
    2 -> 1000
    3 -> 10_000
    _ -> panic as "invalid offset"
  }
  let raw = read(vm, vm.ip + offset)
  let result = case instruction / divisor % 10 {
    0 -> raw
    2 -> vm.base + raw
    1 if !writing -> vm.ip + offset
    _ -> panic as "invalid Intcode parameter mode"
  }
  let assert True = result >= 0
  result
}

fn value(vm: Vm, instruction: Int, offset: Int) -> Int {
  read(vm, address(vm, instruction, offset, False))
}

pub fn run(vm: Vm) -> #(Vm, Event) {
  case run_limited(vm, 1_000_000) {
    #(vm, Running) -> run(vm)
    result -> result
  }
}

pub fn run_limited(vm: Vm, budget: Int) -> #(Vm, Event) {
  case vm.halted, budget <= 0 {
    True, _ -> #(vm, Halted)
    _, True -> #(vm, Running)
    _, _ -> {
      let instruction = read(vm, vm.ip)
      let assert True = instruction >= 0
      let opcode = instruction % 100
      case opcode {
        99 -> #(Vm(..vm, halted: True), Halted)
        1 | 2 | 7 | 8 -> {
          let a = value(vm, instruction, 1)
          let b = value(vm, instruction, 2)
          let target = address(vm, instruction, 3, True)
          let result = case opcode {
            1 -> a + b
            2 -> a * b
            7 ->
              case a < b {
                True -> 1
                False -> 0
              }
            _ ->
              case a == b {
                True -> 1
                False -> 0
              }
          }
          run_limited(
            Vm(..write(vm, target, result), ip: vm.ip + 4),
            budget - 1,
          )
        }
        3 -> {
          let target = address(vm, instruction, 1, True)
          case vm.inputs {
            [] -> #(vm, Blocked)
            [input, ..rest] ->
              run_limited(
                Vm(..write(vm, target, input), ip: vm.ip + 2, inputs: rest),
                budget - 1,
              )
          }
        }
        4 -> #(Vm(..vm, ip: vm.ip + 2), Output(value(vm, instruction, 1)))
        5 | 6 -> {
          let condition = value(vm, instruction, 1)
          let target = value(vm, instruction, 2)
          let next = case { condition != 0 } == { opcode == 5 } {
            True -> {
              let assert True = target >= 0
              target
            }
            False -> vm.ip + 3
          }
          run_limited(Vm(..vm, ip: next), budget - 1)
        }
        9 ->
          run_limited(
            Vm(..vm, ip: vm.ip + 2, base: vm.base + value(vm, instruction, 1)),
            budget - 1,
          )
        _ -> panic as "invalid Intcode opcode"
      }
    }
  }
}

pub fn execute(program: List(Int), inputs: List(Int)) -> List(Int) {
  collect(enqueue(new(program), inputs), [])
}

fn collect(vm: Vm, outputs: List(Int)) -> List(Int) {
  case run(vm) {
    #(vm, Output(value)) -> collect(vm, [value, ..outputs])
    #(_, Halted) -> list.reverse(outputs)
    _ -> panic as "Intcode requested more input"
  }
}

pub fn self_test() {
  let compare =
    parse(
      "3,21,1008,21,8,20,1005,20,22,107,8,21,20,1006,20,31,1106,0,36,98,0,0,1002,21,125,20,4,20,1105,1,46,104,999,1105,1,46,1101,1000,1,20,4,20,1105,1,46,98,99",
    )
  let assert [999] = execute(compare, [7])
  let assert [1000] = execute(compare, [8])
  let assert [1001] = execute(compare, [9])
  let queued = enqueue(new([3, 0, 3, 1, 4, 0, 4, 1, 99]), [42, 9])
  let assert #(next, Output(42)) = run(queued)
  let assert #(_, Output(42)) = run(queued)
  let assert #(_, Output(9)) = run(next)
  let quine = parse("109,1,204,-1,1001,100,1,100,1008,100,16,101,1006,101,0,99")
  let assert True = execute(quine, []) == quine
  let assert [1_219_070_632_396_864] =
    execute(parse("1102,34915192,34915192,7,4,7,99,0"), [])
  let assert #(vm, Blocked) = run(new(parse("109,1000000000,203,7,204,7,99")))
  let assert #(done, Output(42)) = run(enqueue(vm, [42]))
  let assert #(_, Output(9)) = run(enqueue(vm, [9]))
  let assert #(_, Halted) = run(done)
  let assert [0] = execute([4, 1_000_000_000, 99], [])
  let assert #(_, Running) = run_limited(new([1105, 1, 0]), 10)
}
