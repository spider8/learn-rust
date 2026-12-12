use std::sync::{Arc, Mutex};
use std::thread;

fn sum_in_parts(numbers: Vec<i64>, parts: usize) -> i64 {
    let size = numbers.len().div_ceil(parts.max(1)).max(1);
    let mut threads = Vec::new();
    for chunk in numbers.chunks(size) {
        let chunk = chunk.to_vec();
        threads.push(thread::spawn(move || chunk.iter().sum::<i64>()));
    }
    threads.into_iter().map(|t| t.join().unwrap()).sum()
}

fn count_together(threads: usize, times: usize) -> usize {
    let counter = Arc::new(Mutex::new(0));
    let mut handles = Vec::new();
    for _ in 0..threads {
        let counter = Arc::clone(&counter);
        handles.push(thread::spawn(move || {
            for _ in 0..times {
                *counter.lock().unwrap() += 1;
            }
        }));
    }
    for h in handles {
        h.join().unwrap();
    }
    let total = *counter.lock().unwrap();
    total
}

fn main() {
    let numbers: Vec<i64> = (1..=1000).collect();
    println!("{}", sum_in_parts(numbers, 4));
    println!("{}", count_together(4, 250));
}
