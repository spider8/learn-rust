## Pointers that own

A reference borrows: it points to a value that belongs to someone else. A **smart pointer** is a pointer that owns what it points to and does something extra, like freeing the value at the end or counting how many owners it has. `String` and `Vec` already work this way: on the stack, a pointer with some extra information; on the heap, the data, freed when the owner goes out of scope. This chapter shows the three general-purpose ones, `Box`, `Rc` and `RefCell`, and then what changes when the program runs on several threads.

## Box: a value on the heap

`Box<T>` stores a value on the heap and leaves only the pointer on the stack:

```rust
fn main() {
    let b = Box::new(5);
    println!("{}", *b + 1);
}
```

`*b` follows the pointer to the value, as with a reference. There is no reason to put an `i32` on the heap; `Box` is for three situations: a large value you want to move without copying its bytes, a value whose type is only known by the trait it implements (`Box<dyn Trait>`), and a type that contains itself.

The last one is the one that requires `Box`. A linked list is an item followed by another list, or the end:

```rust,compile_fail,E0072
enum List {
    Item(i32, List),
    End,
}

fn main() {}
```

To set aside space for a `List`, the compiler needs its size, which includes the size of a `List`, which includes the size of a `List`… The size would be infinite. A `Box<List>` always has the size of a pointer, and the recursion moves to the heap:

```rust
enum List {
    Item(i32, Box<List>),
    End,
}

use List::{End, Item};

fn sum(list: &List) -> i32 {
    match list {
        Item(value, rest) => value + sum(rest),
        End => 0,
    }
}

fn main() {
    let list = Item(1, Box::new(Item(2, Box::new(Item(3, Box::new(End))))));
    println!("{}", sum(&list));
}
```

In memory, only the first `Item` is on the stack. Each `Box` holds the address of the next item on the heap, drawn right below it:

```memoria
main
  list: -> a  Item(1, Box)
heap
  a: Item(2, Box ↓)
  b: Item(3, Box ↓)
  c: End
```

`sum(rest)` gets a `&Box<List>` where the function asks for a `&List`, and it works: the compiler follows the pointer on its own when the types call for it, which is called *deref coercion*. It is the same mechanism that lets you pass a `&String` where a `&str` is expected.

## Drop: what happens at the end

When an owner goes out of scope, Rust calls the value's `drop`, and that is where `Box`, `String` and `Vec` give their memory back. A type of your own can do something at that moment by implementing the `Drop` trait:

```rust
struct File {
    name: &'static str,
}

impl Drop for File {
    fn drop(&mut self) {
        println!("closing {}", self.name);
    }
}

fn main() {
    let _a = File { name: "a.txt" };
    let b = File { name: "b.txt" };
    println!("working");
    drop(b);
    println!("b is gone");
}
```

Variables are dropped in the reverse order of their creation, at the end of the block. To drop a value earlier, use the `drop(value)` function, which takes ownership and lets the value go out of scope right there. You can't call the `drop` method itself directly, which prevents freeing the same thing twice.

## Rc: more than one owner

Sometimes a value has no obvious owner: several parts of the program use it, and it should live as long as any of them needs it. `Rc<T>` (*reference counted*) counts the owners. `Rc::clone` does not copy the value: it creates one more owner and adds one to the count. When the last owner goes out of scope, the value is freed.

```rust
use std::rc::Rc;

struct Playlist {
    name: String,
}

fn main() {
    let favorites = Rc::new(Playlist { name: String::from("Favorites") });
    let anas = Rc::clone(&favorites);
    println!("{} has {} owners", anas.name, Rc::strong_count(&favorites));
    {
        let bens = Rc::clone(&favorites);
        println!("now {}", Rc::strong_count(&bens));
    }
    println!("back to {}", Rc::strong_count(&favorites));
}
```

Writing `Rc::clone(&x)` instead of `x.clone()` is a convention: it makes clear that only the count changes, not that an expensive copy is made.

`Rc` gives read-only access. If several owners could change the value, the borrowing rules (one writer or many readers) would no longer hold.

## RefCell: the rule checked at run time

There are cases where the compiler can't prove that a borrow is safe, but you know it is. `RefCell<T>` moves the rule of one writer or many readers to the moment the program runs. `borrow()` borrows to read and `borrow_mut()` to write, even when the `RefCell` itself is immutable; if the rule is broken, you get a panic instead of a compile error:

```rust,should_panic
use std::cell::RefCell;

fn main() {
    let balance = RefCell::new(100);
    let reading = balance.borrow();
    *balance.borrow_mut() -= 30;
    println!("{reading}");
}
```

Together with `Rc`, it gives you a value with several owners that can all change it, one at a time:

```rust
use std::cell::RefCell;
use std::rc::Rc;

fn main() {
    let cart = Rc::new(RefCell::new(Vec::new()));
    let anas = Rc::clone(&cart);
    let bens = Rc::clone(&cart);

    anas.borrow_mut().push("coffee");
    bens.borrow_mut().push("bread");

    println!("{:?}", cart.borrow());
}
```

Use `RefCell` sparingly: every mistake it lets compile becomes a possible panic. When you can rearrange the code and let the compiler do the checking, that is better.

## Threads

A **thread** runs a piece of the program at the same time as the rest. `thread::spawn` takes a closure and runs it on a new thread; `join` waits for it to finish and returns what the closure returned:

```rust
use std::thread;

fn main() {
    let numbers = vec![1, 2, 3, 4];
    let sum = thread::spawn(move || numbers.iter().sum::<i32>());
    println!("computing at the same time");
    println!("sum: {}", sum.join().unwrap());
}
```

The `move` is not decoration. The new thread may keep running after the function that created it has finished, so a reference borrowed from that function's stack could be left dangling. Without `move`, the closure would only borrow `numbers`, and the compiler refuses it:

```rust,compile_fail,E0373
use std::thread;

fn main() {
    let numbers = vec![1, 2, 3, 4];
    let sum = thread::spawn(|| numbers.iter().sum::<i32>());
    println!("sum: {}", sum.join().unwrap());
}
```

The order in which different threads print is not guaranteed: two runs of the same program may interleave the lines differently.

## Messages between threads

One way for threads to work together is to send values to each other through a **channel**. `mpsc::channel()` returns both ends: the sender (`tx`) and the receiver (`rx`). Sending a value moves its ownership to the other side:

```rust
use std::sync::mpsc;
use std::thread;

fn main() {
    let (tx, rx) = mpsc::channel();

    for id in 1..=3 {
        let tx = tx.clone();
        thread::spawn(move || {
            tx.send(id * 10).unwrap();
        });
    }
    drop(tx);

    let mut received: Vec<i32> = rx.iter().collect();
    received.sort();
    println!("{received:?}");
}
```

Each thread gets a clone of `tx`. `rx.iter()` yields each message and ends when every `tx` has been dropped; that is why the original is passed to `drop(tx)`. The order of arrival varies, and the `sort` keeps the output the same every time.

## Shared state: Arc and Mutex

The other way is for several threads to use the same value. Two pieces make that safe:

- `Mutex<T>` lets one thread at a time touch the value. `lock()` waits for its turn and returns exclusive access, which releases the lock when it goes out of scope.
- `Arc<T>` is `Rc` for threads: the owner count uses atomic operations, which don't get mixed up when two threads count at the same time.

```rust
use std::sync::{Arc, Mutex};
use std::thread;

fn main() {
    let counter = Arc::new(Mutex::new(0));
    let mut threads = Vec::new();

    for _ in 0..8 {
        let counter = Arc::clone(&counter);
        threads.push(thread::spawn(move || {
            for _ in 0..1000 {
                *counter.lock().unwrap() += 1;
            }
        }));
    }
    for t in threads {
        t.join().unwrap();
    }
    println!("{}", *counter.lock().unwrap());
}
```

The result is always 8000. Without the `Mutex`, two threads could read the same value, add one and write the same result, and counts would be lost. In Rust, this program without a lock doesn't even compile.

## Send and Sync

The compiler knows what can go to another thread through two traits that it implements on its own: `Send` (ownership can pass to another thread) and `Sync` (a reference can be shared between threads). An `Rc` is neither, because its count is not atomic, and trying to send one to a thread is a compile error:

```rust,compile_fail,E0277
use std::rc::Rc;
use std::thread;

fn main() {
    let data = Rc::new(5);
    let other = Rc::clone(&data);
    thread::spawn(move || println!("{other}")).join().unwrap();
}
```

This is what is called *fearless concurrency*: the classic threading bugs, like two writes at the same time or data freed while another thread is using it, become compile errors.

## Summary

- `Box<T>` puts a value on the heap; it is what makes recursive types possible.
- `Drop` runs at the end of a value's life; `drop(x)` brings that end forward.
- `Rc<T>` counts the owners of a read-only value; `RefCell<T>` checks borrows at run time, with a panic if the rule is broken.
- `thread::spawn(move || …)` runs on a new thread; `join` waits for the result.
- Channels (`mpsc`) send values between threads; `Arc<Mutex<T>>` shares a value that all of them can change, one at a time.
- `Send` and `Sync` let the compiler refuse what is not safe across threads.
