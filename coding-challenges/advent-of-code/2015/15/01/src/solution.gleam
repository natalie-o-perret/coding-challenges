import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

type Ingredient {
  Ingredient(
    capacity: Int,
    durability: Int,
    flavor: Int,
    texture: Int,
    calories: Int,
  )
}

fn property(field: String, expected: String) -> Int {
  let assert [name, value] = string.split(string.trim(field), " ")
  let assert True = name == expected
  let assert Ok(value) = int.parse(value)
  value
}

fn parse(source: String) -> List(Ingredient) {
  source
  |> string.split("\n")
  |> list.map(string.trim)
  |> list.filter(fn(line) { line != "" })
  |> list.map(fn(line) {
    let assert [name, fields] = string.split(line, ":")
    let assert True = name != ""
    let assert [capacity, durability, flavor, texture, calories] =
      string.split(fields, ",")
    Ingredient(
      property(capacity, "capacity"),
      property(durability, "durability"),
      property(flavor, "flavor"),
      property(texture, "texture"),
      property(calories, "calories"),
    )
  })
}

fn add(totals: Ingredient, ingredient: Ingredient, amount: Int) -> Ingredient {
  Ingredient(
    totals.capacity + amount * ingredient.capacity,
    totals.durability + amount * ingredient.durability,
    totals.flavor + amount * ingredient.flavor,
    totals.texture + amount * ingredient.texture,
    totals.calories + amount * ingredient.calories,
  )
}

fn search(
  ingredients: List(Ingredient),
  remaining: Int,
  totals: Ingredient,
  require_calories: Bool,
) -> Int {
  let assert [first, ..rest] = ingredients
  case rest {
    [] -> {
      let totals = add(totals, first, remaining)
      case require_calories && totals.calories != 500 {
        True -> 0
        False ->
          int.max(0, totals.capacity)
          * int.max(0, totals.durability)
          * int.max(0, totals.flavor)
          * int.max(0, totals.texture)
      }
    }
    _ ->
      int.range(from: 0, to: remaining + 1, with: 0, run: fn(best, amount) {
        int.max(
          best,
          search(
            rest,
            remaining - amount,
            add(totals, first, amount),
            require_calories,
          ),
        )
      })
  }
}

fn best_score(
  ingredients: List(Ingredient),
  require_calories: Bool,
) -> Result(Int, Nil) {
  case ingredients {
    [] -> Error(Nil)
    _ ->
      Ok(search(ingredients, 100, Ingredient(0, 0, 0, 0, 0), require_calories))
  }
}

pub fn main() {
  let sample =
    parse(
      "Butterscotch: capacity -1, durability -2, flavor 6, texture 3, calories 8\nCinnamon: capacity 2, durability 3, flavor -2, texture -1, calories 3",
    )
  let assert Ok(62_842_880) = best_score(sample, False)
  let assert Ok(57_600_000) = best_score(sample, True)
  let good = Ingredient(1, 1, 1, 1, 5)
  list.each([False, True], fn(constrained) {
    let assert Ok(100_000_000) =
      best_score([Ingredient(-1, -1, -1, -1, 5), good], constrained)
    let assert Ok(100_000_000) = best_score([good, good, good], constrained)
    let assert Ok(0) = best_score([Ingredient(-1, -1, 1, 1, 5)], constrained)
  })
  let assert Ok(0) = best_score([Ingredient(1, 1, 1, 1, 4)], True)
  let assert Ok(100_000_000) = best_score([Ingredient(1, 1, 1, 1, 4)], False)
  let assert Error(Nil) = best_score([], False)
  let assert Ok(answer) = best_score(parse(aoc.read_input()), False)
  io.println("Gleam: " <> int.to_string(answer))
}
