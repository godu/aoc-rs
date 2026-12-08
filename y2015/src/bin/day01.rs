use common::read_input;

#[path = "../../verify/day01/lib.rs"]
mod verified;

// ============================================================================
// Parsing
// ============================================================================

fn parse(input: &str) -> &[u8] {
    let bytes = input.trim().as_bytes();
    if let Some(&b) = bytes.iter().find(|&&b| b != b'(' && b != b')') {
        unreachable!("unexpected character: {:?}", char::from(b));
    }
    bytes
}

// ============================================================================
// Solutions
// ============================================================================

fn part1(input: &str) -> i32 {
    verified::final_floor(parse(input))
}

fn part2(input: &str) -> usize {
    verified::first_basement(parse(input))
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
        parse("(x)");
    }

    #[test]
    fn test_part2() {
        let cases = [
            (")", 1),
            ("()())", 5),
            ("(()))", 5),
            ("())((", 3),
            ("(((", 0),
            ("", 0),
        ];
        for (input, expected) in cases {
            assert_eq!(part2(input), expected, "input: {input}");
        }
    }
}
