use std::fs;

const MODULUS: u64 = 33_554_393;

fn positive(text: &str) -> Result<u64, &'static str> {
    if text.is_empty() || !text.bytes().all(|c| c.is_ascii_digit()) {
        return Err("Row and column must be positive integers");
    }
    let value = text.parse::<u64>().map_err(|_| "Coordinate exceeds u64")?;
    if value == 0 {
        return Err("Row and column must be positive");
    }
    Ok(value)
}

fn parse(text: &str) -> Result<(u64, u64), &'static str> {
    let pair: Vec<_> = text.split_whitespace().collect();
    if pair.len() == 2
        && pair
            .iter()
            .all(|word| word.bytes().all(|c| c.is_ascii_digit()))
    {
        return Ok((positive(pair[0])?, positive(pair[1])?));
    }
    let words: Vec<_> = text
        .split(|c: char| !c.is_ascii_alphanumeric() && c != '-' && c != '+')
        .filter(|word| !word.is_empty())
        .collect();
    let mut row = None;
    let mut column = None;
    for (i, word) in words.iter().enumerate() {
        let destination = if word.eq_ignore_ascii_case("row") {
            &mut row
        } else if word.eq_ignore_ascii_case("column") {
            &mut column
        } else {
            continue;
        };
        if destination.is_some() {
            return Err("Expected exactly one row and one column");
        }
        *destination = Some(positive(words.get(i + 1).ok_or("Missing coordinate")?)?);
    }
    Ok((row.ok_or("Missing row")?, column.ok_or("Missing column")?))
}

fn mod_power(mut base: u64, mut exponent: u128) -> u64 {
    let mut result = 1;
    while exponent > 0 {
        if exponent % 2 == 1 {
            result = result * base % MODULUS;
        }
        base = base * base % MODULUS;
        exponent /= 2;
    }
    result
}

fn code(row: u64, column: u64) -> Result<u64, &'static str> {
    if row == 0 || column == 0 {
        return Err("Row and column must be positive");
    }
    let diagonal = u128::from(row) + u128::from(column) - 2;
    let (a, b) = if diagonal % 2 == 0 {
        (diagonal / 2, diagonal + 1)
    } else {
        (diagonal, (diagonal + 1) / 2)
    };
    // The multiplier has period MODULUS - 1, so reduce before the triangular product.
    let period = u128::from(MODULUS - 1);
    let index = ((a % period) * (b % period) + u128::from(column - 1)) % period;
    Ok(20_151_125 * mod_power(252_533, index) % MODULUS)
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    assert_eq!(mod_power(252_533, u128::from(MODULUS - 1)), 1);
    assert_eq!(code(1, 1)?, 20_151_125);
    assert_eq!(code(2, 1)?, 31_916_031);
    assert_eq!(code(1, 2)?, 18_749_137);
    assert_eq!(code(6, 6)?, 27_995_004);
    assert_eq!(parse("row 6, column 6")?, (6, 6));
    assert_eq!(parse(" 2\n1 ")?, (2, 1));
    assert_eq!(parse("Ignore 17: column 2, row 1.")?, (1, 2));
    for invalid in [
        "",
        "0 1",
        "-1 2",
        "1 2 3",
        "row 1",
        "row -1, column 2",
        "row 1, column 0",
        "row 1, row 2, column 3",
        "row 1x, column 2",
    ] {
        assert!(parse(invalid).is_err());
    }
    assert!(code(0, 1).is_err());
    assert!(code(1, 0).is_err());
    let (row, column) = parse(&fs::read_to_string("../input.txt")?)?;
    println!("Rust: {}", code(row, column)?);
    Ok(())
}
