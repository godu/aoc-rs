use common::read_input;

// ============================================================================
// Parsing
// ============================================================================

fn parse(input: &str) -> impl Iterator<Item = i32> + '_ {
    input.trim().bytes().map(|b| match b {
        b'(' => 1,
        b')' => -1,
        _ => unreachable!("unexpected character: {:?}", char::from(b)),
    })
}

// ============================================================================
// Solutions
// ============================================================================

fn part1(input: &str) -> i32 {
    parse(input).sum()
}

fn part2(input: &str) -> usize {
    parse(input)
        .scan(0, |floor, d| {
            *floor += d;
            Some(*floor)
        })
        .position(|s| s < 0)
        .map(|i| i + 1)
        .unwrap_or(0)
}

fn main() {
    let input = read_input(2015, 1);
    println!("Part 1: {}", part1(&input));
    println!("Part 2: {}", part2(&input));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_part1() {
        let cases = [
            ("(())", 0),
            ("()()", 0),
            ("(((", 3),
            ("(()(()(", 3),
            ("))(((((", 3),
            ("())", -1),
            ("))(", -1),
            (")))", -3),
            (")())())", -3),
        ];
        for (input, expected) in cases {
            assert_eq!(part1(input), expected, "input: {input}");
        }
    }

    #[test]
    fn test_part1_ignores_surrounding_whitespace() {
        assert_eq!(part1("(()\n"), 1);
    }

    #[test]
    #[should_panic(expected = "unexpected character")]
    fn test_parse_rejects_garbage() {
        parse("(x)").sum::<i32>();
    }

    #[test]
    fn test_part2() {
        let cases = [(")", 1), ("()())", 5), ("(()))", 5), ("())((", 3)];
        for (input, expected) in cases {
            assert_eq!(part2(input), expected, "input: {input}");
        }
    }
}
