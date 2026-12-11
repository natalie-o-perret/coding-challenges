pub fn sparse(lengths: &[usize], size: usize, rounds: usize) -> Vec<usize> {
    assert!(
        size > 0 && lengths.iter().all(|&n| n <= size),
        "Invalid knot lengths or size"
    );
    let mut values: Vec<usize> = (0..size).collect();
    let (mut position, mut skip) = (0, 0);
    for _ in 0..rounds {
        for &length in lengths {
            for i in 0..length / 2 {
                values.swap((position + i) % size, (position + length - 1 - i) % size);
            }
            position = (position + length + skip) % size;
            skip = (skip + 1) % size;
        }
    }
    values
}

pub fn hash(text: &str) -> Vec<u8> {
    let lengths: Vec<usize> = text
        .bytes()
        .map(usize::from)
        .chain([17, 31, 73, 47, 23])
        .collect();
    sparse(&lengths, 256, 64)
        .chunks(16)
        .map(|block| block.iter().fold(0, |a, &b| a ^ b as u8))
        .collect()
}
