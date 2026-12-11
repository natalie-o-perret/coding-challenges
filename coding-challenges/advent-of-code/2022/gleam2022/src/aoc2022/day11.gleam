import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

type Monkey {
  Monkey(
    items: List(Int),
    operator: String,
    operand: Option(Int),
    divisor: Int,
    yes: Int,
    no: Int,
    count: Int,
  )
}

fn parse(s: String) -> dict.Dict(Int, Monkey) {
  s
  |> string.trim
  |> string.split("\n\n")
  |> list.index_map(fn(block, i) {
    let rows = string.split(block, "\n")
    let assert [_, expression] = string.split(u.at(rows, 2), " = old ")
    let assert [op, operand] = string.split(expression, " ")
    let assert [divisor] = u.numbers(u.at(rows, 3))
    let assert [yes] = u.numbers(u.at(rows, 4))
    let assert [no] = u.numbers(u.at(rows, 5))
    #(
      i,
      Monkey(
        u.numbers(u.at(rows, 1)),
        op,
        case operand {
          "old" -> None
          _ -> Some(u.number(operand))
        },
        divisor,
        yes,
        no,
        0,
      ),
    )
  })
  |> dict.from_list
}

fn turn(
  monkeys: dict.Dict(Int, Monkey),
  i: Int,
  relief: Bool,
  modulus: Int,
) -> dict.Dict(Int, Monkey) {
  let assert Ok(monkey) = dict.get(monkeys, i)
  case monkey.items {
    [] -> monkeys
    [old, ..rest] -> {
      let operand = case monkey.operand {
        None -> old
        Some(n) -> n
      }
      let value = case monkey.operator {
        "+" -> old + operand
        "*" -> old * operand
        _ -> panic as "Invalid operation"
      }
      let value = case relief {
        True -> value / 3
        False -> value % modulus
      }
      let target = case value % monkey.divisor == 0 {
        True -> monkey.yes
        False -> monkey.no
      }
      let monkeys =
        dict.insert(
          monkeys,
          i,
          Monkey(..monkey, items: rest, count: monkey.count + 1),
        )
      let assert Ok(destination) = dict.get(monkeys, target)
      let monkeys =
        dict.insert(
          monkeys,
          target,
          Monkey(..destination, items: list.append(destination.items, [value])),
        )
      turn(monkeys, i, relief, modulus)
    }
  }
}

pub fn business(s: String, rounds: Int, relief: Bool) -> Int {
  let monkeys = parse(s)
  let modulus =
    dict.values(monkeys) |> list.map(fn(m) { m.divisor }) |> u.product
  let monkeys =
    list.fold(u.range(1, rounds), monkeys, fn(monkeys, _) {
      list.fold(u.range(0, dict.size(monkeys) - 1), monkeys, fn(monkeys, i) {
        turn(monkeys, i, relief, modulus)
      })
    })
  dict.values(monkeys)
  |> list.map(fn(m) { m.count })
  |> list.sort(int.compare)
  |> list.reverse
  |> list.take(2)
  |> u.product
}

pub fn solve(s: String, part: Int) -> String {
  business(
    s,
    case part {
      1 -> 20
      _ -> 10_000
    },
    part == 1,
  )
  |> int.to_string
}

pub fn self_test(_part: Int) {
  let assert 2 =
    business(
      "Monkey 0:\n Starting items: 0\n Operation: new = old + 1\n Test: divisible by 2\n If true: throw to monkey 1\n If false: throw to monkey 0\n\nMonkey 1:\n Starting items: \n Operation: new = old + 1\n Test: divisible by 1\n If true: throw to monkey 0\n If false: throw to monkey 0",
      1,
      False,
    )
  Nil
}
