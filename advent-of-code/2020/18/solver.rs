struct Parser<'a> {
    text: &'a [u8],
    at: usize,
    advanced: bool,
}
impl Parser<'_> {
    fn space(&mut self) {
        while self.at < self.text.len() && self.text[self.at].is_ascii_whitespace() {
            self.at += 1;
        }
    }
    fn expression(&mut self, minimum: u8) -> u128 {
        self.space();
        assert!(self.at < self.text.len(), "Missing operand");
        let mut value = if self.text[self.at] == b'(' {
            self.at += 1;
            let value = self.expression(0);
            self.space();
            assert_eq!(self.text.get(self.at), Some(&b')'), "Missing parenthesis");
            self.at += 1;
            value
        } else {
            let start = self.at;
            while self.at < self.text.len() && self.text[self.at].is_ascii_digit() {
                self.at += 1;
            }
            assert!(self.at > start, "Expected number");
            std::str::from_utf8(&self.text[start..self.at])
                .unwrap()
                .parse::<u128>()
                .unwrap()
        };
        loop {
            self.space();
            let op = self.text.get(self.at).copied().unwrap_or(0);
            if op != b'+' && op != b'*' {
                break;
            }
            let precedence = if self.advanced && op == b'+' { 2 } else { 1 };
            if precedence < minimum {
                break;
            }
            self.at += 1;
            let right = self.expression(precedence + 1);
            value = if op == b'+' {
                value.checked_add(right)
            } else {
                value.checked_mul(right)
            }
            .expect("Arithmetic overflow");
        }
        value
    }
}
pub fn solve(source: &str, part: u8) -> String {
    assert!(!source.trim().is_empty(), "Expected expressions");
    let mut total = 0u128;
    for line in source.lines() {
        let mut parser = Parser {
            text: line.as_bytes(),
            at: 0,
            advanced: part == 2,
        };
        let value = parser.expression(0);
        parser.space();
        assert_eq!(parser.at, parser.text.len(), "Trailing tokens");
        total = total.checked_add(value).expect("Sum overflow");
    }
    total.to_string()
}
pub fn check() {
    assert_eq!(solve("1 + 2 * 3 + 4 * 5 + 6", 1), "71");
    assert_eq!(solve("1 + 2 * 3 + 4 * 5 + 6", 2), "231");
    assert_eq!(solve("12 * (3 + 4)", 2), "84");
}
