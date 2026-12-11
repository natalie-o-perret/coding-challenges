import gleam/int
import intcode2019 as ic

fn finish(vm: ic.Vm) -> Int {
  case ic.run(vm) {
    #(vm, ic.Halted) -> ic.read(vm, 0)
    #(_, ic.Blocked) -> panic as "unexpected input"
    #(vm, _) -> finish(vm)
  }
}

fn alarm(program: List(Int), noun: Int, verb: Int) -> Int {
  ic.new(program) |> ic.write(1, noun) |> ic.write(2, verb) |> finish
}

fn search(program: List(Int), target: Int, noun: Int, verb: Int) -> Int {
  case noun >= 100, verb >= 100 {
    True, _ -> panic as "no noun and verb"
    _, True -> search(program, target, noun + 1, 0)
    _, _ ->
      case alarm(program, noun, verb) == target {
        True -> noun * 100 + verb
        False -> search(program, target, noun, verb + 1)
      }
  }
}

pub fn solve(text: String, part: Int) -> String {
  let p = ic.parse(text)
  case part {
    1 -> alarm(p, 12, 2)
    _ -> search(p, 19_690_720, 0, 0)
  }
  |> int.to_string
}

pub fn check() -> Bool {
  ic.self_test()
  alarm([1, 0, 0, 0, 99], 0, 0) == 2 && search([1, 0, 0, 0, 99], 2, 0, 0) == 0
}
