fn contar_vogais(texto: &str) -> usize {
    let mut total = 0;
    let mut contar = |c: char| {
        if "aeiouáéíóúâêôãõ".contains(c.to_ascii_lowercase()) {
            total += 1;
        }
    };
    for c in texto.chars() {
        contar(c);
    }
    total
}

fn main() {
    println!("{}", contar_vogais("Programação em Rust"));
}
