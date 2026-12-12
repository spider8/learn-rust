use super::*;

/// A soma em partes é a soma de tudo
#[test]
fn soma() {
    let numeros: Vec<i64> = (1..=1000).collect();
    assert_eq!(soma_em_partes(numeros, 4), 500_500);
}

/// Partes que não dividem certo também funcionam
#[test]
fn partes_desiguais() {
    assert_eq!(soma_em_partes(vec![1, 2, 3, 4, 5, 6, 7], 3), 28);
    assert_eq!(soma_em_partes(vec![10, 20], 5), 30);
}

/// Uma lista vazia soma zero
#[test]
fn vazia() {
    assert_eq!(soma_em_partes(Vec::new(), 4), 0);
}

/// Cada thread conta as suas vezes, e nenhuma se perde
#[test]
fn contador() {
    assert_eq!(contar_juntos(8, 1000), 8000);
    assert_eq!(contar_juntos(1, 5), 5);
}

/// Sem threads, nada é contado
#[test]
fn sem_threads() {
    assert_eq!(contar_juntos(0, 100), 0);
}
