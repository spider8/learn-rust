use std::sync::{Arc, Mutex};
use std::thread;

fn soma_em_partes(numeros: Vec<i64>, partes: usize) -> i64 {
    let tamanho = numeros.len().div_ceil(partes.max(1)).max(1);
    let mut threads = Vec::new();
    for pedaco in numeros.chunks(tamanho) {
        let pedaco = pedaco.to_vec();
        threads.push(thread::spawn(move || pedaco.iter().sum::<i64>()));
    }
    threads.into_iter().map(|t| t.join().unwrap()).sum()
}

// Lê o contador sem esperar as threads terminarem.
fn contar_juntos(threads: usize, vezes: usize) -> usize {
    let contador = Arc::new(Mutex::new(0));
    for _ in 0..threads {
        let contador = Arc::clone(&contador);
        thread::spawn(move || {
            for _ in 0..vezes {
                *contador.lock().unwrap() += 1;
            }
        });
    }
    let total = *contador.lock().unwrap();
    total
}

fn main() {}
