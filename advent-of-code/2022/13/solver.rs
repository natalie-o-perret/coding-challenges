use std::cmp::Ordering;
#[derive(Clone, Debug)]
enum Packet {
    Number(i128),
    List(Vec<Packet>),
}
fn parse(bytes: &[u8], pos: &mut usize) -> Packet {
    if bytes[*pos] == b'[' {
        *pos += 1;
        let mut list = Vec::new();
        while bytes[*pos] != b']' {
            if !list.is_empty() {
                assert_eq!(bytes[*pos], b',');
                *pos += 1;
            }
            list.push(parse(bytes, pos));
        }
        *pos += 1;
        Packet::List(list)
    } else {
        let start = *pos;
        if bytes[*pos] == b'-' {
            *pos += 1;
        }
        while *pos < bytes.len() && bytes[*pos].is_ascii_digit() {
            *pos += 1;
        }
        Packet::Number(
            std::str::from_utf8(&bytes[start..*pos])
                .unwrap()
                .parse()
                .unwrap(),
        )
    }
}
fn compare(a: &Packet, b: &Packet) -> Ordering {
    match (a, b) {
        (Packet::Number(x), Packet::Number(y)) => x.cmp(y),
        (Packet::List(x), Packet::List(y)) => {
            for (a, b) in x.iter().zip(y) {
                let c = compare(a, b);
                if c != Ordering::Equal {
                    return c;
                }
            }
            x.len().cmp(&y.len())
        }
        (Packet::Number(_), _) => compare(&Packet::List(vec![a.clone()]), b),
        (_, Packet::Number(_)) => compare(a, &Packet::List(vec![b.clone()])),
    }
}
pub fn solve(s: &str, part: u8) -> String {
    let mut packets: Vec<_> = s
        .lines()
        .filter(|l| !l.is_empty())
        .map(|l| {
            let mut p = 0;
            let v = parse(l.as_bytes(), &mut p);
            assert_eq!(p, l.len());
            (v, 0)
        })
        .collect();
    assert_eq!(packets.len() % 2, 0);
    if part == 1 {
        return packets
            .chunks(2)
            .enumerate()
            .filter(|(_, pair)| compare(&pair[0].0, &pair[1].0) == Ordering::Less)
            .map(|(i, _)| i + 1)
            .sum::<usize>()
            .to_string();
    }
    for (n, tag) in [(2, 1), (6, 2)] {
        packets.push((
            Packet::List(vec![Packet::List(vec![Packet::Number(n)])]),
            tag,
        ));
    }
    packets.sort_by(|a, b| compare(&a.0, &b.0));
    packets
        .iter()
        .enumerate()
        .filter(|(_, v)| v.1 != 0)
        .map(|(i, _)| i + 1)
        .product::<usize>()
        .to_string()
}
