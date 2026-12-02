use std::fs;
use std::path::PathBuf;

/// Read the puzzle input for a given year and day from `inputs/<year>/dayNN.txt`.
pub fn read_input(year: u16, day: u8) -> String {
    let path: PathBuf = [
        env!("CARGO_MANIFEST_DIR"),
        "..",
        "inputs",
        &year.to_string(),
        &format!("day{day:02}.txt"),
    ]
    .iter()
    .collect();
    fs::read_to_string(&path).unwrap_or_else(|_| panic!("Failed to read {}", path.display()))
}
