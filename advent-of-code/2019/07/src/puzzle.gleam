import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import intcode2019 as ic

fn machine(machines: Dict(Int, ic.Vm), i: Int) -> ic.Vm {
  let assert Ok(vm) = dict.get(machines, i)
  vm
}

fn feedback(
  machines: Dict(Int, ic.Vm),
  i: Int,
  last: Int,
  have: Bool,
  progress: Bool,
) -> Int {
  case i {
    5 ->
      case machine(machines, 4).halted {
        True -> {
          let assert True = have
          last
        }
        False -> {
          let assert True = progress
          feedback(machines, 0, last, have, False)
        }
      }
    _ -> {
      let vm = machine(machines, i)
      case vm.halted {
        True -> feedback(machines, i + 1, last, have, progress)
        False -> {
          let #(vm, event) = ic.run(vm)
          let machines = dict.insert(machines, i, vm)
          case event {
            ic.Output(value) -> {
              let j = { i + 1 } % 5
              let machines =
                dict.insert(
                  machines,
                  j,
                  ic.enqueue(machine(machines, j), [value]),
                )
              feedback(
                machines,
                i + 1,
                case i {
                  4 -> value
                  _ -> last
                },
                have || i == 4,
                True,
              )
            }
            ic.Halted -> feedback(machines, i + 1, last, have, True)
            ic.Blocked | ic.Running ->
              feedback(machines, i + 1, last, have, progress)
          }
        }
      }
    }
  }
}

fn signal(program: List(Int), phases: List(Int), looped: Bool) -> Int {
  case looped {
    False ->
      list.fold(phases, 0, fn(value, phase) {
        let assert Ok(output) = list.last(ic.execute(program, [phase, value]))
        output
      })
    True -> {
      let machines =
        phases
        |> list.index_map(fn(phase, i) {
          #(i, ic.enqueue(ic.new(program), [phase]))
        })
        |> dict.from_list
      let machines =
        dict.insert(machines, 0, ic.enqueue(machine(machines, 0), [0]))
      feedback(machines, 0, 0, False, False)
    }
  }
}

pub fn solve(text: String, part: Int) -> String {
  let program = ic.parse(text)
  let phases = case part {
    1 -> [0, 1, 2, 3, 4]
    _ -> [5, 6, 7, 8, 9]
  }
  let assert Ok(answer) =
    phases
    |> list.permutations
    |> list.map(fn(p) { signal(program, p, part == 2) })
    |> list.reduce(int.max)
  int.to_string(answer)
}

pub fn check() -> Bool {
  ic.self_test()
  solve("3,15,3,16,1002,16,10,16,1,16,15,15,4,15,99,0,0", 1) == "43210"
  && solve(
    "3,26,1001,26,-4,26,3,27,1002,27,2,27,1,27,26,27,4,27,1001,28,-1,28,1005,28,6,99,0,0,5",
    2,
  )
  == "139629729"
}
