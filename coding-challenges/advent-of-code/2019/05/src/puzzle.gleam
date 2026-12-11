import gleam/int
import gleam/list
import intcode2019 as ic

pub fn solve(text: String, part: Int) -> String {
  let outputs =
    ic.execute(ic.parse(text), [
      case part {
        1 -> 1
        _ -> 5
      },
    ])
  let assert [answer, ..rest] = list.reverse(outputs)
  let assert True = part != 1 || list.all(rest, fn(n) { n == 0 })
  int.to_string(answer)
}

pub fn check() -> Bool {
  ic.self_test()
  solve("3,0,4,0,99", 1) == "1"
  && solve("3,0,4,0,99", 2) == "5"
  && ic.execute([3, 9, 8, 9, 10, 9, 4, 9, 99, -1, 8], [8]) == [1]
}
