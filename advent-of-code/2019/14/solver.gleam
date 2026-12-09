import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

type Reaction {
  Reaction(amount: Int, inputs: List(#(String, Int)))
}

fn chemical(term: String) -> #(String, Int) {
  let assert [count, name] = term |> string.trim |> string.split(" ")
  let assert Ok(count) = int.parse(count)
  let assert True =
    count > 0
    && name != ""
    && list.all(string.to_utf_codepoints(name), fn(cp) {
      let c = string.utf_codepoint_to_int(cp)
      c >= 65 && c <= 90
    })
  #(name, count)
}

fn visit(r: Dict(String, Reaction), name: String, active: List(String)) {
  case name {
    "ORE" -> Nil
    _ -> {
      let assert False = list.contains(active, name)
      let assert Ok(rx) = dict.get(r, name)
      list.each(rx.inputs, fn(i) { visit(r, i.0, [name, ..active]) })
    }
  }
}

fn parse(text: String) -> Dict(String, Reaction) {
  let r =
    text
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
    |> list.fold(dict.new(), fn(r, line) {
      let assert [left, right] = string.split(line, " => ")
      let #(name, amount) = chemical(right)
      let assert False = name == "ORE" || dict.has_key(r, name)
      dict.insert(
        r,
        name,
        Reaction(amount, list.map(string.split(left, ", "), chemical)),
      )
    })
  visit(r, "FUEL", [])
  r
}

fn need(
  r: Dict(String, Reaction),
  surplus: Dict(String, Int),
  name: String,
  amount: Int,
) -> #(Int, Dict(String, Int)) {
  case name {
    "ORE" -> #(amount, surplus)
    _ -> {
      let available = dict.get(surplus, name) |> result_unwrap
      let used = int.min(available, amount)
      let amount = amount - used
      let assert Ok(rx) = dict.get(r, name)
      let batches = { amount + rx.amount - 1 } / rx.amount
      let surplus =
        dict.insert(
          surplus,
          name,
          available - used + batches * rx.amount - amount,
        )
      list.fold(rx.inputs, #(0, surplus), fn(state, i) {
        let #(n, surplus) = need(r, state.1, i.0, i.1 * batches)
        #(state.0 + n, surplus)
      })
    }
  }
}

fn result_unwrap(r: Result(Int, Nil)) -> Int {
  case r {
    Ok(n) -> n
    Error(_) -> 0
  }
}

fn ore(r: Dict(String, Reaction), fuel: Int) -> Int {
  let assert True = fuel >= 0
  need(r, dict.new(), "FUEL", fuel).0
}

fn upper(r: Dict(String, Reaction), budget: Int, high: Int) -> Int {
  case ore(r, high) <= budget {
    True -> upper(r, budget, high * 2)
    False -> high
  }
}

fn binary(r: Dict(String, Reaction), budget: Int, low: Int, high: Int) -> Int {
  case low + 1 >= high {
    True -> low
    False -> {
      let mid = { low + high } / 2
      case ore(r, mid) <= budget {
        True -> binary(r, budget, mid, high)
        False -> binary(r, budget, low, mid)
      }
    }
  }
}

fn maximum_fuel(r: Dict(String, Reaction), budget: Int) -> Int {
  let assert True = budget >= 0
  binary(r, budget, 0, upper(r, budget, 1))
}

pub fn solve(text: String, part: Int) -> String {
  let r = parse(text)
  int.to_string(case part {
    1 -> ore(r, 1)
    _ -> maximum_fuel(r, 1_000_000_000_000)
  })
}

pub fn self_test() {
  let r =
    parse(
      "10 ORE => 10 A\n1 ORE => 1 B\n7 A, 1 B => 1 C\n7 A, 1 C => 1 D\n7 A, 1 D => 1 E\n7 A, 1 E => 1 FUEL",
    )
  let s = parse("3 ORE => 2 A\n3 A => 1 FUEL")
  let assert 31 = ore(r, 1)
  let assert 62 = ore(r, 2)
  let assert 9 = ore(s, 2)
  let assert 2 = maximum_fuel(s, 9)
  let assert 0 = maximum_fuel(s, 0)
}
