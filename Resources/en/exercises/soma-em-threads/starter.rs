use std::sync::{Arc, Mutex};
use std::thread;

// Implement both functions with real threads.

fn sum_in_parts(numbers: Vec<i64>, parts: usize) -> i64 {
    0
}

fn count_together(threads: usize, times: usize) -> usize {
    0
}

fn main() {
    let numbers: Vec<i64> = (1..=1000).collect();
    println!("{}", sum_in_parts(numbers, 4));
    println!("{}", count_together(4, 250));
}
