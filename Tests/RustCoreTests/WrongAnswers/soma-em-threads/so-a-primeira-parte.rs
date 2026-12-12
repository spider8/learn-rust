use std::sync::{Arc, Mutex};
use std::thread;

// Divide pelo número de partes sem arredondar para cima: o resto fica de fora.
fn soma_em_partes(numeros: Vec<i64>, partes: usize) -> i64 {
    let tamanho = (numeros.len() / partes.max(1)).max(1);
    let mut threads = Vec::new();
    for pedaco in numeros.chunks(tamanho).take(partes) {
        let pedaco = pedaco.to_vec();
        threads.push(thread::spawn(move || pedaco.iter().sum::<i64>()));
    }
    threads.into_iter().map(|t| t.join().unwrap()).sum()
}

fn contar_juntos(threads: usize, vezes: usize) -> usize {
    let contador = Arc::new(Mutex::new(0));
    let mut handles = Vec::new();
    for _ in 0..threads {
        let contador = Arc::clone(&contador);
        handles.push(thread::spawn(move || {
            for _ in 0..vezes {
                *contador.lock().unwrap() += 1;
            }
        }));
    }
    for h in handles {
        h.join().unwrap();
    }
    let total = *contador.lock().unwrap();
    total
}

fn main() {}
