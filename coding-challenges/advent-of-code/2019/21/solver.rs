#[path = "../intcode.rs"]
mod intcode;
fn instructions(run: bool) -> Vec<(&'static str, u8, u8)> {
    let mut code = Vec::new();
    for (i, c) in b"ABC".iter().enumerate() {
        code.push(("NOT", *c, if i == 0 { b'J' } else { b'T' }));
        if i > 0 {
            code.push(("OR", b'T', b'J'));
        }
    }
    code.push(("AND", b'D', b'J'));
    if run {
        code.extend([
            ("NOT", b'E', b'T'),
            ("NOT", b'T', b'T'),
            ("OR", b'H', b'T'),
            ("AND", b'T', b'J'),
        ]);
    }
    code
}
fn validate(code: &[(&str, u8, u8)], run: bool) {
    assert!(code.len() <= 15);
    for mask in 0..512 {
        let mut r = [false; 26];
        for i in 0..9 {
            r[i] = mask & (1 << i) != 0;
        }
        let expected = r[3] && !(r[0] && r[1] && r[2]) && (!run || r[4] || r[7]);
        for &(op, s, t) in code {
            let (a, b) = (r[(s - b'A') as usize], r[(t - b'A') as usize]);
            r[(t - b'A') as usize] = match op {
                "NOT" => !a,
                "AND" => a && b,
                "OR" => a || b,
                _ => panic!("invalid spring operation"),
            };
        }
        assert_eq!(r[(b'J' - b'A') as usize], expected);
    }
}
fn script(run: bool) -> String {
    let code = instructions(run);
    validate(&code, run);
    let mut text = code
        .iter()
        .map(|(op, s, t)| format!("{op} {} {}\n", *s as char, *t as char))
        .collect::<String>();
    text.push_str(if run { "RUN\n" } else { "WALK\n" });
    text
}
pub fn answer(text: &str, part2: bool) -> i64 {
    let outputs = intcode::execute(
        &intcode::parse(text),
        &script(part2).bytes().map(i64::from).collect::<Vec<_>>(),
    );
    let damage = *outputs.last().expect("missing springdroid output");
    assert!(damage > 255, "springdroid did not report hull damage");
    damage
}
pub fn checks() {
    intcode::self_test();
    validate(&instructions(false), false);
    validate(&instructions(true), true);
    assert_eq!(answer("3,0,1001,0,256,0,4,0,99", false), 334);
    assert_eq!(answer("3,0,1001,0,256,0,4,0,99", true), 334);
}
