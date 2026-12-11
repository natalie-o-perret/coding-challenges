import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string
import intcode2019 as ic

fn get(panels: Dict(#(Int, Int), Int), p: #(Int, Int)) -> Int {
  case dict.get(panels, p) {
    Ok(c) -> c
    Error(_) -> 0
  }
}

fn robot(
  vm: ic.Vm,
  panels: Dict(#(Int, Int), Int),
  painted: Dict(#(Int, Int), Nil),
  p: #(Int, Int),
  d: Int,
  pending: List(Int),
) -> #(Dict(#(Int, Int), Int), Dict(#(Int, Int), Nil)) {
  let #(vm, event) = ic.run(vm)
  case event {
    ic.Halted -> {
      let assert [] = pending
      #(panels, painted)
    }
    ic.Running -> robot(vm, panels, painted, p, d, pending)
    ic.Blocked -> {
      let assert [] = pending
      robot(ic.enqueue(vm, [get(panels, p)]), panels, painted, p, d, pending)
    }
    ic.Output(value) -> {
      let assert True = value == 0 || value == 1
      case pending {
        [] -> robot(vm, panels, painted, p, d, [value])
        [colour] -> {
          let d =
            {
              d
              + case value {
                1 -> 1
                _ -> 3
              }
            }
            % 4
          let delta = case d {
            0 -> #(0, -1)
            1 -> #(1, 0)
            2 -> #(0, 1)
            _ -> #(-1, 0)
          }
          robot(
            vm,
            dict.insert(panels, p, colour),
            dict.insert(painted, p, Nil),
            #(p.0 + delta.0, p.1 + delta.1),
            d,
            [],
          )
        }
        _ -> panic as "Invalid paint pair"
      }
    }
  }
}

fn paint(program, initial) {
  robot(
    ic.new(program),
    dict.from_list([#(#(0, 0), initial)]),
    dict.new(),
    #(0, 0),
    0,
    [],
  )
}

fn trim_right(s: String) -> String {
  string.trim_end(s)
}

fn range(first: Int, last: Int) -> List(Int) {
  int.range(first, last + 1, [], fn(xs, i) { [i, ..xs] }) |> list.reverse
}

fn render(panels: Dict(#(Int, Int), Int)) -> String {
  let white =
    dict.to_list(panels)
    |> list.filter(fn(p) { p.1 == 1 })
    |> list.map(fn(p) { p.0 })
  case white {
    [] -> ""
    [first, ..] -> {
      let bounds =
        list.fold(white, #(first.0, first.0, first.1, first.1), fn(b, p) {
          #(
            int.min(b.0, p.0),
            int.max(b.1, p.0),
            int.min(b.2, p.1),
            int.max(b.3, p.1),
          )
        })
      range(bounds.2, bounds.3)
      |> list.map(fn(y) {
        range(bounds.0, bounds.1)
        |> list.map(fn(x) {
          case get(panels, #(x, y)) {
            1 -> "#"
            _ -> " "
          }
        })
        |> string.concat
        |> trim_right
      })
      |> string.join("\n")
    }
  }
}

pub fn solve(text: String, part: Int) -> String {
  let #(panels, painted) =
    paint(ic.parse(text), case part {
      2 -> 1
      _ -> 0
    })
  case part {
    1 -> int.to_string(dict.size(painted))
    _ -> render(panels)
  }
}

pub fn self_test() {
  let #(panels, painted) =
    paint([3, 100, 104, 1, 104, 1, 3, 100, 104, 1, 104, 0, 99], 0)
  let assert 2 = dict.size(painted)
  let assert "##" = render(panels)
  let #(black, _) = paint([104, 0, 104, 0, 99], 1)
  let assert "" = render(black)
}
