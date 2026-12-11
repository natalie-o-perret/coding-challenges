import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/set.{type Set}
import gleam/string
import intcode2019.{type Event, type Vm, Blocked, Output, Running}

type Room {
  Room(name: String, doors: List(String), items: List(String))
}

type Reply {
  Reply(vm: Vm, text: String, state: Event)
}

type Graph =
  Dict(String, Dict(String, String))

type Search {
  Search(
    pending: List(String),
    snapshots: Dict(String, Vm),
    descriptions: Dict(String, String),
    graph: Graph,
    items: List(#(String, String)),
    checkpoint: Option(#(String, String)),
    found: Option(String),
  )
}

fn password(text: String) -> Option(String) {
  case string.split_once(text, "typing ") {
    Error(_) -> None
    Ok(#(_, tail)) ->
      case string.split_once(tail, " on the keypad") {
        Error(_) -> None
        Ok(#(digits, _)) ->
          case int.parse(digits) {
            Ok(_) -> Some(digits)
            Error(_) -> None
          }
      }
  }
}

fn section(text: String, heading: String) -> List(String) {
  section_lines(string.split(text, "\n"), heading)
}

fn section_lines(lines: List(String), heading: String) -> List(String) {
  case lines {
    [] -> []
    [line, ..rest] if line == heading -> bullets(rest)
    [_, ..rest] -> section_lines(rest, heading)
  }
}

fn bullets(lines: List(String)) -> List(String) {
  case lines {
    [] -> []
    [line, ..rest] ->
      case string.starts_with(line, "- ") {
        True -> [string.drop_start(line, 2), ..bullets(rest)]
        False -> []
      }
  }
}

fn room(text: String) -> Room {
  last_room(string.split(text, "\n"), None)
}

fn last_room(lines: List(String), found: Option(Room)) -> Room {
  case lines {
    [] -> {
      let assert Some(room) = found
      room
    }
    [line, ..rest] ->
      case string.starts_with(line, "== ") && string.ends_with(line, " ==") {
        True -> {
          let name = line |> string.drop_start(3) |> string.drop_end(3)
          let tail = string.join(rest, "\n")
          last_room(
            rest,
            Some(Room(
              name,
              section(tail, "Doors here lead:"),
              section(tail, "Items here:"),
            )),
          )
        }
        False -> last_room(rest, found)
      }
  }
}

fn exchange(vm: Vm, command: Option(String)) -> Reply {
  let vm = case command {
    None -> vm
    Some(command) ->
      intcode2019.enqueue(
        vm,
        string.to_utf_codepoints(command <> "\n")
          |> list.map(string.utf_codepoint_to_int),
      )
  }
  drain(vm, [], 0)
}

fn drain(vm: Vm, output: List(String), size: Int) -> Reply {
  // shortcut: bounded trials reject non-terminating traps, raise limits for larger adventures
  case size >= 100_000 {
    True -> Reply(vm, string.join(list.reverse(output), ""), Running)
    False ->
      case intcode2019.run_limited(vm, 1_000_000) {
        #(next, Output(value)) -> {
          let assert True = value >= 0 && value < 128
          let assert Ok(codepoint) = string.utf_codepoint(value)
          drain(
            next,
            [string.from_utf_codepoints([codepoint]), ..output],
            size + 1,
          )
        }
        #(next, state) ->
          Reply(next, string.join(list.reverse(output), ""), state)
      }
  }
}

fn safe_item(snapshot: Vm, item: String) -> Bool {
  let taken = exchange(snapshot, Some("take " <> item))
  case taken.state {
    Blocked -> {
      let inventory = exchange(taken.vm, Some("inv"))
      case
        inventory.state == Blocked
        && list.contains(
          section(inventory.text, "Items in your inventory:"),
          item,
        )
      {
        False -> False
        True -> {
          let dropped = exchange(inventory.vm, Some("drop " <> item))
          case dropped.state {
            Blocked -> {
              let inventory = exchange(dropped.vm, Some("inv"))
              inventory.state == Blocked
              && !list.contains(
                section(inventory.text, "Items in your inventory:"),
                item,
              )
            }
            _ -> False
          }
        }
      }
    }
    _ -> False
  }
}

fn route(graph: Graph, start: String, target: String) -> List(String) {
  route_queue(graph, [#(start, [])], set.from_list([start]), target)
}

fn route_queue(
  graph: Graph,
  queue: List(#(String, List(String))),
  seen: Set(String),
  target: String,
) -> List(String) {
  let assert [#(current, path), ..rest] = queue
  case current == target {
    True -> path
    False -> {
      let assert Ok(edges) = dict.get(graph, current)
      let #(queue, seen) =
        list.fold(dict.to_list(edges), #(rest, seen), fn(state, edge) {
          let #(queue, seen) = state
          let #(direction, neighbour) = edge
          case set.contains(seen, neighbour) {
            True -> state
            False -> #(
              list.append(queue, [#(neighbour, list.append(path, [direction]))]),
              set.insert(seen, neighbour),
            )
          }
        })
      route_queue(graph, queue, seen, target)
    }
  }
}

fn visit_doors(
  doors: List(String),
  current: String,
  snapshot: Vm,
  search: Search,
) -> Search {
  case search.found, doors {
    Some(_), _ -> search
    _, [] -> search
    _, [direction, ..rest] -> {
      let assert True =
        list.contains(["north", "south", "east", "west"], direction)
      let reply = exchange(snapshot, Some(direction))
      let next = case password(reply.text) {
        Some(code) -> Search(..search, found: Some(code))
        None -> {
          let assert Blocked = reply.state
          case string.contains(reply.text, "Alert!") {
            True -> Search(..search, checkpoint: Some(#(current, direction)))
            False -> {
              let destination = room(reply.text).name
              let assert Ok(edges) = dict.get(search.graph, current)
              let graph =
                dict.insert(
                  search.graph,
                  current,
                  dict.insert(edges, direction, destination),
                )
              case dict.has_key(search.snapshots, destination) {
                True -> Search(..search, graph: graph)
                False ->
                  Search(
                    ..search,
                    graph: dict.insert(graph, destination, dict.new()),
                    snapshots: dict.insert(
                      search.snapshots,
                      destination,
                      reply.vm,
                    ),
                    descriptions: dict.insert(
                      search.descriptions,
                      destination,
                      reply.text,
                    ),
                    pending: list.append(search.pending, [destination]),
                  )
              }
            }
          }
        }
      }
      visit_doors(rest, current, snapshot, next)
    }
  }
}

fn explore(search: Search) -> Search {
  case search.found, search.pending {
    Some(_), _ -> search
    _, [] -> search
    _, [current, ..rest] -> {
      let assert Ok(snapshot) = dict.get(search.snapshots, current)
      let assert Ok(description) = dict.get(search.descriptions, current)
      let info = room(description)
      let items =
        list.fold(info.items, search.items, fn(items, item) {
          case safe_item(snapshot, item) {
            True -> list.append(items, [#(current, item)])
            False -> items
          }
        })
      explore(visit_doors(
        info.doors,
        current,
        snapshot,
        Search(..search, pending: rest, items: items),
      ))
    }
  }
}

fn travel(
  vm: Vm,
  graph: Graph,
  current: String,
  target: String,
) -> #(Vm, String) {
  let #(vm, current) =
    list.fold(
      route(graph, current, target),
      #(vm, current),
      fn(state, direction) {
        let #(vm, _) = state
        let reply = exchange(vm, Some(direction))
        let assert Blocked = reply.state
        #(reply.vm, room(reply.text).name)
      },
    )
  let assert True = current == target
  #(vm, current)
}

fn subsets(vm: Vm, held: List(String), direction: String) -> Option(String) {
  case held {
    [] -> password(exchange(vm, Some(direction)).text)
    [item, ..rest] -> {
      let without = exchange(vm, Some("drop " <> item))
      let assert Blocked = without.state
      case subsets(without.vm, rest, direction) {
        Some(code) -> Some(code)
        None -> subsets(vm, rest, direction)
      }
    }
  }
}

fn solve(source: String) -> String {
  let opening = exchange(intcode2019.new(intcode2019.parse(source)), None)
  case password(opening.text) {
    Some(code) -> code
    None -> {
      let assert Blocked = opening.state
      let first = room(opening.text).name
      let search =
        explore(Search(
          [first],
          dict.from_list([#(first, opening.vm)]),
          dict.from_list([#(first, opening.text)]),
          dict.from_list([#(first, dict.new())]),
          [],
          None,
          None,
        ))
      case search.found {
        Some(code) -> code
        None -> {
          let assert Some(#(checkpoint, direction)) = search.checkpoint
          let #(vm, current) =
            list.fold(search.items, #(opening.vm, first), fn(state, entry) {
              let #(vm, current) = state
              let #(location, item) = entry
              let #(vm, _) = travel(vm, search.graph, current, location)
              let reply = exchange(vm, Some("take " <> item))
              let assert Blocked = reply.state
              #(reply.vm, location)
            })
          let #(vm, _) = travel(vm, search.graph, current, checkpoint)
          let inventory = exchange(vm, Some("inv"))
          let assert Blocked = inventory.state
          let held = section(inventory.text, "Items in your inventory:")
          let expected = list.map(search.items, fn(entry) { entry.1 })
          let assert True = set.from_list(held) == set.from_list(expected)
          let assert Some(code) = subsets(inventory.vm, held, direction)
          code
        }
      }
    }
  }
}

pub fn main() {
  intcode2019.self_test()
  let assert Some("98765") = password("typing 98765 on the keypad")
  let assert None = password("Room 42")
  let assert "Dock" =
    room(
      "== Old ==\n\n== Dock ==\nDoors here lead:\n- east\n\nItems here:\n- coin\n",
    ).name
  let assert Running = exchange(intcode2019.new([1105, 1, 0]), None).state
  io.println("Gleam: " <> solve(aoc.read_input()))
}
