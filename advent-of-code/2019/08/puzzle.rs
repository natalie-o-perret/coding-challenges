pub fn decode(text: &str, width: usize, height: usize, part: u8) -> String {
    let data = text.trim().as_bytes();
    let size = width * height;
    assert!(
        !data.is_empty() && data.len() % size == 0 && data.iter().all(u8::is_ascii_digit),
        "invalid image"
    );
    let layers: Vec<_> = data.chunks(size).collect();
    if part == 1 {
        let layer = layers
            .iter()
            .min_by_key(|l| l.iter().filter(|&&c| c == b'0').count())
            .unwrap();
        return (layer.iter().filter(|&&c| c == b'1').count()
            * layer.iter().filter(|&&c| c == b'2').count())
        .to_string();
    }
    let pixels: Vec<_> = (0..size)
        .map(|i| {
            match layers
                .iter()
                .map(|l| l[i])
                .find(|&c| c != b'2')
                .unwrap_or(b'2')
            {
                b'1' => '#',
                b'0' | b'2' => ' ',
                _ => panic!("invalid visible pixel"),
            }
        })
        .collect();
    pixels
        .chunks(width)
        .map(|r| r.iter().collect::<String>())
        .collect::<Vec<_>>()
        .join("\n")
}
pub fn solve(text: &str, part: u8) -> String {
    decode(text, 25, 6, part)
}
pub fn check() -> bool {
    decode("123456789012", 3, 2, 1) == "1" && decode("0222112222120000", 2, 2, 2) == " #\n# "
}
