import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import intcode2019 as ic

type Network {
  Network(
    machines: Dict(Int, ic.Vm),
    buffers: Dict(Int, List(Int)),
    nat: Option(#(Int, Int)),
    activity: Bool,
  )
}

fn machine(n: Network, i: Int) -> ic.Vm {
  let assert Ok(vm) = dict.get(n.machines, i)
  vm
}

fn buffer(n: Network, i: Int) -> List(Int) {
  case dict.get(n.buffers, i) {
    Ok(b) -> b
    Error(_) -> []
  }
}

fn pump(
  n: Network,
  i: Int,
  size: Int,
  part2: Bool,
  fed_idle: Bool,
) -> Result(Network, Int) {
  let #(vm, event) = ic.run(machine(n, i))
  let n = Network(..n, machines: dict.insert(n.machines, i, vm))
  case event {
    ic.Output(v) -> {
      let b = [v, ..buffer(n, i)]
      let n = Network(..n, activity: True)
      case b {
        [y, x, target] -> {
          let n = Network(..n, buffers: dict.insert(n.buffers, i, []))
          case target {
            255 ->
              case part2 {
                False -> Error(y)
                True ->
                  pump(
                    Network(..n, nat: Some(#(x, y))),
                    i,
                    size,
                    part2,
                    fed_idle,
                  )
              }
            _ -> {
              let assert True = target >= 0 && target < size
              let vm = ic.enqueue(machine(n, target), [x, y])
              pump(
                Network(..n, machines: dict.insert(n.machines, target, vm)),
                i,
                size,
                part2,
                fed_idle,
              )
            }
          }
        }
        _ ->
          pump(
            Network(..n, buffers: dict.insert(n.buffers, i, b)),
            i,
            size,
            part2,
            fed_idle,
          )
      }
    }
    ic.Blocked ->
      case fed_idle {
        True -> Ok(n)
        False ->
          pump(
            Network(
              ..n,
              machines: dict.insert(n.machines, i, ic.enqueue(vm, [-1])),
            ),
            i,
            size,
            part2,
            True,
          )
      }
    ic.Halted -> panic as "NIC halted"
    ic.Running -> pump(n, i, size, part2, fed_idle)
  }
}

fn sweep(n: Network, i: Int, size: Int, part2: Bool) -> Result(Network, Int) {
  case i == size {
    True -> Ok(n)
    False -> {
      let n = Network(..n, activity: n.activity || machine(n, i).inputs != [])
      case pump(n, i, size, part2, False) {
        Error(y) -> Error(y)
        Ok(n) -> sweep(n, i + 1, size, part2)
      }
    }
  }
}

fn run(n: Network, size: Int, part2: Bool, last_y: Option(Int)) -> Int {
  case sweep(Network(..n, activity: False), 0, size, part2) {
    Error(y) -> y
    Ok(n) -> {
      let idle =
        !n.activity
        && list.all(dict.values(n.machines), fn(vm) { vm.inputs == [] })
        && list.all(dict.values(n.buffers), fn(b) { b == [] })
      case idle, n.nat {
        True, Some(#(x, y)) ->
          case last_y == Some(y) {
            True -> y
            False ->
              run(
                Network(
                  ..n,
                  machines: dict.insert(
                    n.machines,
                    0,
                    ic.enqueue(machine(n, 0), [x, y]),
                  ),
                ),
                size,
                part2,
                Some(y),
              )
          }
        _, _ -> run(n, size, part2, last_y)
      }
    }
  }
}

pub fn network(program: List(Int), part2: Bool, size: Int) -> Int {
  let assert True = size > 0
  let machines =
    int.range(0, size, dict.new(), fn(d, i) {
      dict.insert(d, i, ic.enqueue(ic.new(program), [i]))
    })
  run(Network(machines, dict.new(), None, False), size, part2, None)
}

pub fn answer(text: String, part2: Bool) -> Int {
  network(ic.parse(text), part2, 50)
}

pub fn checks() {
  ic.self_test()
  let p =
    ic.parse(
      "3,100,104,255,4,100,4,100,3,101,1008,101,-1,102,1005,102,8,3,103,104,255,1001,101,1,101,4,101,4,103,1105,1,8",
    )
  let assert 0 = network(p, False, 2)
  let assert 1 = network(p, True, 2)
  let assert 0 = network(p, True, 1)
}
