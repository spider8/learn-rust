use std::sync::{Arc, Mutex};
use std::thread;

// Implemente as duas funções com threads de verdade.

fn soma_em_partes(numeros: Vec<i64>, partes: usize) -> i64 {
    0
}

fn contar_juntos(threads: usize, vezes: usize) -> usize {
    0
}

fn main() {
    let numeros: Vec<i64> = (1..=1000).collect();
    println!("{}", soma_em_partes(numeros, 4));
    println!("{}", contar_juntos(4, 250));
}
