use super::*;

/// Conta as vogais, com e sem acento
#[test]
fn vogais() {
    assert_eq!(contar_vogais("Programação em Rust"), 7);
    assert_eq!(contar_vogais("céu"), 2);
}

/// Maiúsculas também contam
#[test]
fn maiusculas() {
    assert_eq!(contar_vogais("AEIOU"), 5);
}

/// Sem vogais, zero
#[test]
fn nenhuma() {
    assert_eq!(contar_vogais("xyz"), 0);
}
