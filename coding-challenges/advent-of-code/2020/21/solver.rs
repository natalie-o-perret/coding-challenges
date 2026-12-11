use std::collections::{BTreeMap, BTreeSet};
fn word(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|c| c.is_ascii_lowercase())
}
fn search(
    candidates: &BTreeMap<String, BTreeSet<String>>,
    mapping: &mut BTreeMap<String, String>,
    used: &mut BTreeSet<String>,
    solutions: &mut Vec<BTreeMap<String, String>>,
) {
    if mapping.len() == candidates.len() {
        solutions.push(mapping.clone());
        return;
    }
    let (allergen, options) = candidates
        .iter()
        .filter(|(a, _)| !mapping.contains_key(*a))
        .map(|(a, c)| (a, c.difference(used).cloned().collect::<Vec<_>>()))
        .min_by_key(|(_, c)| c.len())
        .unwrap();
    for ingredient in options {
        mapping.insert(allergen.clone(), ingredient.clone());
        used.insert(ingredient.clone());
        search(candidates, mapping, used, solutions);
        mapping.remove(allergen);
        used.remove(&ingredient);
        if solutions.len() > 1 {
            return;
        }
    }
}
pub fn solve(source: &str, part: u8) -> String {
    let mut foods = Vec::new();
    let mut candidates: BTreeMap<String, BTreeSet<String>> = BTreeMap::new();
    for line in source.lines() {
        let (ingredients, allergens) = line
            .strip_suffix(')')
            .and_then(|s| s.split_once(" (contains "))
            .expect("Invalid food");
        let ingredients: Vec<String> = ingredients.split(' ').map(str::to_owned).collect();
        let allergens: Vec<&str> = allergens.split(", ").collect();
        assert!(ingredients.iter().all(|s| word(s)) && allergens.iter().all(|s| word(s)));
        let set: BTreeSet<String> = ingredients.iter().cloned().collect();
        assert_eq!(set.len(), ingredients.len());
        assert_eq!(
            allergens.iter().collect::<BTreeSet<_>>().len(),
            allergens.len()
        );
        for allergen in allergens {
            candidates
                .entry(allergen.to_owned())
                .and_modify(|c| *c = c.intersection(&set).cloned().collect())
                .or_insert(set.clone());
        }
        foods.push(ingredients);
    }
    assert!(!foods.is_empty());
    let mut solutions = Vec::new();
    search(
        &candidates,
        &mut BTreeMap::new(),
        &mut BTreeSet::new(),
        &mut solutions,
    );
    assert_eq!(
        solutions.len(),
        1,
        "Allergen bijection missing or ambiguous"
    );
    let mapping = &solutions[0];
    if part == 2 {
        mapping.values().cloned().collect::<Vec<_>>().join(",")
    } else {
        let dangerous: BTreeSet<&String> = mapping.values().collect();
        foods
            .iter()
            .flatten()
            .filter(|s| !dangerous.contains(s))
            .count()
            .to_string()
    }
}
pub fn check() {
    let text = "mxmxvkd kfcds sqjhc nhms (contains dairy, fish)\ntrh fvjkl sbzzf mxmxvkd (contains dairy)\nsqjhc fvjkl (contains soy)\nsqjhc mxmxvkd sbzzf (contains fish)";
    assert_eq!(solve(text, 1), "5");
    assert_eq!(solve(text, 2), "mxmxvkd,sqjhc,fvjkl");
}
