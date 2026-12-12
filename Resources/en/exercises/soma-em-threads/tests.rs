use super::*;

/// The sum in parts is the sum of everything
#[test]
fn sum() {
    let numbers: Vec<i64> = (1..=1000).collect();
    assert_eq!(sum_in_parts(numbers, 4), 500_500);
}

/// Parts that don't divide evenly work too
#[test]
fn uneven_parts() {
    assert_eq!(sum_in_parts(vec![1, 2, 3, 4, 5, 6, 7], 3), 28);
    assert_eq!(sum_in_parts(vec![10, 20], 5), 30);
}

/// An empty list sums to zero
#[test]
fn empty() {
    assert_eq!(sum_in_parts(Vec::new(), 4), 0);
}

/// Each thread counts its own times, and none are lost
#[test]
fn counter() {
    assert_eq!(count_together(8, 1000), 8000);
    assert_eq!(count_together(1, 5), 5);
}

/// With no threads, nothing is counted
#[test]
fn no_threads() {
    assert_eq!(count_together(0, 100), 0);
}
