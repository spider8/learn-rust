fn count_vowels(text: &str) -> usize {
    let mut total = 0;
    let mut count = |c: char| {
        if "aeiouáéíóúàèìòùäëïöü".contains(c.to_ascii_lowercase()) {
            total += 1;
        }
    };
    for c in text.chars() {
        count(c);
    }
    total
}

fn main() {
    println!("{}", count_vowels("Programming in Rust"));
}
