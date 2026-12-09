import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string

fn word(s: String) -> Bool {
  s != ""
  && list.all(string.to_utf_codepoints(s), fn(cp) {
    let c = string.utf_codepoint_to_int(cp)
    c >= 97 && c <= 122
  })
}

fn search(
  candidates: Dict(String, Set(String)),
  mapping: Dict(String, String),
  used: Set(String),
) -> List(Dict(String, String)) {
  case dict.size(mapping) == dict.size(candidates) {
    True -> [mapping]
    False -> {
      let assert [#(allergen, options), ..] =
        candidates
        |> dict.to_list
        |> list.filter(fn(pair) { !dict.has_key(mapping, pair.0) })
        |> list.map(fn(pair) { #(pair.0, set.difference(pair.1, used)) })
        |> list.sort(fn(a, b) { int.compare(set.size(a.1), set.size(b.1)) })
      options
      |> set.to_list
      |> list.fold([], fn(solutions, ingredient) {
        case list.length(solutions) > 1 {
          True -> solutions
          False ->
            list.append(
              solutions,
              search(
                candidates,
                dict.insert(mapping, allergen, ingredient),
                set.insert(used, ingredient),
              ),
            )
            |> list.take(2)
        }
      })
    }
  }
}

pub fn solve(source: String, part: Int) -> String {
  let foods =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim_end
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert [ingredients, body] = string.split(line, " (contains ")
      let assert True = string.ends_with(body, ")")
      let ingredients = string.split(ingredients, " ")
      let allergens = body |> string.drop_end(1) |> string.split(", ")
      let assert True =
        list.all(ingredients, word)
        && list.all(allergens, word)
        && set.size(set.from_list(ingredients)) == list.length(ingredients)
        && set.size(set.from_list(allergens)) == list.length(allergens)
      #(ingredients, allergens)
    })
  let candidates =
    list.fold(foods, dict.new(), fn(candidates, food) {
      let ingredients = set.from_list(food.0)
      list.fold(food.1, candidates, fn(candidates, allergen) {
        let options = case dict.get(candidates, allergen) {
          Ok(old) -> set.intersection(old, ingredients)
          Error(_) -> ingredients
        }
        dict.insert(candidates, allergen, options)
      })
    })
  let assert [mapping] = search(candidates, dict.new(), set.new())
    as "Allergen bijection missing or ambiguous"
  case part {
    2 ->
      mapping
      |> dict.keys
      |> list.sort(string.compare)
      |> list.map(fn(a) {
        let assert Ok(i) = dict.get(mapping, a)
        i
      })
      |> string.join(",")
    _ -> {
      let dangerous = mapping |> dict.values |> set.from_list
      foods
      |> list.flat_map(fn(food) { food.0 })
      |> list.filter(fn(i) { !set.contains(dangerous, i) })
      |> list.length
      |> int.to_string
    }
  }
}

pub fn check() {
  let text =
    "mxmxvkd kfcds sqjhc nhms (contains dairy, fish)\ntrh fvjkl sbzzf mxmxvkd (contains dairy)\nsqjhc fvjkl (contains soy)\nsqjhc mxmxvkd sbzzf (contains fish)"
  let assert "5" = solve(text, 1)
  let assert "mxmxvkd,sqjhc,fvjkl" = solve(text, 2)
}
