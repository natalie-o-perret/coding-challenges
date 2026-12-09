import gleam/dict
import gleam/int
import gleam/list
import intcode2019 as ic

fn game(
  vm: ic.Vm,
  free: Bool,
  tiles,
  pending: List(Int),
  score: Int,
  ball: Int,
  paddle: Int,
) -> #(Int, Int) {
  let #(vm, event) = ic.run(vm)
  case event {
    ic.Halted -> {
      let assert [] = pending
      #(
        dict.values(tiles) |> list.filter(fn(t) { t == 2 }) |> list.length,
        score,
      )
    }
    ic.Running -> game(vm, free, tiles, pending, score, ball, paddle)
    ic.Blocked -> {
      let assert True = free && pending == []
      let d = case ball > paddle, ball < paddle {
        True, _ -> 1
        _, True -> -1
        _, _ -> 0
      }
      game(ic.enqueue(vm, [d]), free, tiles, [], score, ball, paddle)
    }
    ic.Output(value) ->
      case pending {
        [x, y] ->
          case x == -1 && y == 0 {
            True -> game(vm, free, tiles, [], value, ball, paddle)
            False -> {
              let assert True = x >= 0 && y >= 0 && value >= 0 && value <= 4
              game(
                vm,
                free,
                dict.insert(tiles, #(x, y), value),
                [],
                score,
                case value {
                  4 -> x
                  _ -> ball
                },
                case value {
                  3 -> x
                  _ -> paddle
                },
              )
            }
          }
        _ ->
          game(
            vm,
            free,
            tiles,
            list.append(pending, [value]),
            score,
            ball,
            paddle,
          )
      }
  }
}

fn play(program: List(Int), free: Bool) -> #(Int, Int) {
  let vm = ic.new(program)
  let vm = case free {
    True -> ic.write(vm, 0, 2)
    False -> vm
  }
  game(vm, free, dict.new(), [], 0, 0, 0)
}

pub fn solve(text: String, part: Int) -> String {
  let result = play(ic.parse(text), part == 2)
  int.to_string(case part {
    1 -> result.0
    _ -> result.1
  })
}

pub fn self_test() {
  let assert #(0, 0) =
    play([104, 0, 104, 0, 104, 2, 104, 0, 104, 0, 104, 0, 99], False)
  let assert #(0, 1) =
    play(
      [2, 50, 51, 52, 104, 2, 104, 0, 104, 4, 3, 53, 104, -1, 104, 0, 4, 53, 99],
      True,
    )
}
