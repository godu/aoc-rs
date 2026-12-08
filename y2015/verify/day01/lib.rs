pub fn delta(b: u8) -> i32 {
    match b {
        b'(' => 1,
        b')' => -1,
        _ => 0,
    }
}

pub fn final_floor(bytes: &[u8]) -> i32 {
    let mut floor = 0;
    let mut i = 0;
    while i < bytes.len() {
        floor += delta(bytes[i]);
        i += 1;
    }
    floor
}

pub fn first_basement(bytes: &[u8]) -> usize {
    let mut floor = 0;
    let mut i = 0;
    while i < bytes.len() {
        floor += delta(bytes[i]);
        i += 1;
        if floor < 0 {
            return i;
        }
    }
    0
}
