use std::fs;

type Ingredient = [i64; 5];

fn parse(source: &str) -> Result<Vec<Ingredient>, &'static str> {
    source
        .lines()
        .filter(|line| !line.trim().is_empty())
        .map(|line| {
            let (name, properties) = line.split_once(':').ok_or("Invalid ingredient")?;
            if name.trim().is_empty() {
                return Err("Missing name");
            }
            let fields: Vec<_> = properties.split(',').collect();
            if fields.len() != 5 {
                return Err("Invalid properties");
            }
            let mut ingredient = [0; 5];
            for (i, expected) in ["capacity", "durability", "flavor", "texture", "calories"]
                .iter()
                .enumerate()
            {
                let words: Vec<_> = fields[i].split_whitespace().collect();
                if words.len() != 2 || words[0] != *expected {
                    return Err("Invalid property");
                }
                ingredient[i] = words[1].parse().map_err(|_| "Invalid value")?;
            }
            Ok(ingredient)
        })
        .collect()
}

fn search(
    ingredients: &[Ingredient],
    remaining: i64,
    totals: Ingredient,
    require_calories: bool,
) -> i64 {
    let add = |amount| std::array::from_fn(|i| totals[i] + amount * ingredients[0][i]);
    if ingredients.len() == 1 {
        let totals: Ingredient = add(remaining);
        if require_calories && totals[4] != 500 {
            return 0;
        }
        return totals[..4].iter().map(|&total| total.max(0)).product();
    }
    (0..=remaining)
        .map(|amount| {
            search(
                &ingredients[1..],
                remaining - amount,
                add(amount),
                require_calories,
            )
        })
        .max()
        .unwrap()
}

fn best_score(ingredients: &[Ingredient], require_calories: bool) -> Result<i64, &'static str> {
    if ingredients.is_empty() {
        return Err("Empty ingredients");
    }
    Ok(search(ingredients, 100, [0; 5], require_calories))
}

fn main() {
    let sample = parse("Butterscotch: capacity -1, durability -2, flavor 6, texture 3, calories 8\nCinnamon: capacity 2, durability 3, flavor -2, texture -1, calories 3").unwrap();
    assert_eq!(best_score(&sample, false), Ok(62842880));
    assert_eq!(best_score(&sample, true), Ok(57600000));
    for constrained in [false, true] {
        assert_eq!(
            best_score(&[[-1, -1, -1, -1, 5], [1, 1, 1, 1, 5]], constrained),
            Ok(100000000)
        );
        assert_eq!(
            best_score(&[[1, 1, 1, 1, 5]; 3], constrained),
            Ok(100000000)
        );
        assert_eq!(best_score(&[[-1, -1, 1, 1, 5]], constrained), Ok(0));
    }
    assert_eq!(best_score(&[[1, 1, 1, 1, 4]], true), Ok(0));
    assert_eq!(best_score(&[[1, 1, 1, 1, 4]], false), Ok(100000000));
    assert!(best_score(&[], false).is_err());
    let ingredients = parse(&fs::read_to_string("../input.txt").expect("Cannot read input"))
        .expect("Invalid input");
    println!("Rust: {}", best_score(&ingredients, false).unwrap());
}
