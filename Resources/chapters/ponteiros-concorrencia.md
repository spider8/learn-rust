## Ponteiros que são donos

Uma referência empresta: ela aponta para um valor que pertence a outro. Um **smart pointer** é um ponteiro que é dono do que aponta e faz algo a mais, como liberar o valor no fim ou contar quantos donos ele tem. `String` e `Vec` já são assim: na pilha, um ponteiro com informações extras; no heap, os dados, liberados quando o dono sai de escopo. Este capítulo mostra os três de uso geral, `Box`, `Rc` e `RefCell`, e depois o que muda quando o programa roda em várias threads.

## Box: um valor no heap

`Box<T>` guarda um valor no heap e deixa na pilha só o ponteiro:

```rust
fn main() {
    let b = Box::new(5);
    println!("{}", *b + 1);
}
```

O `*b` segue o ponteiro até o valor, como numa referência. Guardar um `i32` no heap não tem motivo; o `Box` serve para três situações: um valor grande que você quer mover sem copiar os bytes, um valor cujo tipo só se conhece pela trait que ele implementa (`Box<dyn Trait>`), e um tipo que contém a si mesmo.

O último é o que exige o `Box`. Uma lista encadeada é um item seguido de outra lista, ou o fim:

```rust,compile_fail,E0072
enum Lista {
    Item(i32, Lista),
    Fim,
}

fn main() {}
```

Para reservar espaço para uma `Lista`, o compilador precisa do tamanho dela, que inclui o de uma `Lista`, que inclui o de uma `Lista`… O tamanho seria infinito. Um `Box<Lista>` tem sempre o tamanho de um ponteiro, e a recursão passa a ficar no heap:

```rust
enum Lista {
    Item(i32, Box<Lista>),
    Fim,
}

use Lista::{Fim, Item};

fn soma(lista: &Lista) -> i32 {
    match lista {
        Item(valor, resto) => valor + soma(resto),
        Fim => 0,
    }
}

fn main() {
    let lista = Item(1, Box::new(Item(2, Box::new(Item(3, Box::new(Fim))))));
    println!("{}", soma(&lista));
}
```

Na memória, só o primeiro `Item` fica na pilha. Cada `Box` guarda o endereço do item seguinte no heap, desenhado logo abaixo:

```memoria
main
  lista: -> a  Item(1, Box)
heap
  a: Item(2, Box ↓)
  b: Item(3, Box ↓)
  c: Fim
```

O `soma(resto)` recebe um `&Box<Lista>` onde a função pede `&Lista`, e funciona: o compilador segue o ponteiro sozinho quando os tipos pedem, o que se chama *deref coercion*. É o mesmo mecanismo que deixa passar um `&String` onde se pede `&str`.

## Drop: o que acontece no fim

Quando um dono sai de escopo, o Rust chama o `drop` do valor, e é ali que `Box`, `String` e `Vec` devolvem a memória. Um tipo seu pode fazer algo nesse momento implementando a trait `Drop`:

```rust
struct Arquivo {
    nome: &'static str,
}

impl Drop for Arquivo {
    fn drop(&mut self) {
        println!("fechando {}", self.nome);
    }
}

fn main() {
    let _a = Arquivo { nome: "a.txt" };
    let b = Arquivo { nome: "b.txt" };
    println!("trabalhando");
    drop(b);
    println!("b já foi");
}
```

As variáveis são descartadas na ordem contrária à da criação, no fim do bloco. Para descartar antes, use a função `drop(valor)`, que toma a posse e deixa o valor sair de escopo ali. O método `drop` em si não pode ser chamado direto, o que evita liberar a mesma coisa duas vezes.

## Rc: mais de um dono

Às vezes um valor não tem um dono óbvio: vários pedaços do programa o usam, e ele deve viver enquanto algum deles precisar. `Rc<T>` (*reference counted*) conta os donos. `Rc::clone` não copia o valor: cria mais um dono e soma um na contagem. Quando o último dono sai de escopo, o valor é liberado.

```rust
use std::rc::Rc;

struct Playlist {
    nome: String,
}

fn main() {
    let favoritas = Rc::new(Playlist { nome: String::from("Favoritas") });
    let da_ana = Rc::clone(&favoritas);
    println!("{} tem {} donos", da_ana.nome, Rc::strong_count(&favoritas));
    {
        let do_rui = Rc::clone(&favoritas);
        println!("agora {}", Rc::strong_count(&do_rui));
    }
    println!("de volta a {}", Rc::strong_count(&favoritas));
}
```

Escrever `Rc::clone(&x)` em vez de `x.clone()` é costume: deixa claro que é só a contagem, não uma cópia cara.

O `Rc` dá acesso só de leitura. Se vários donos pudessem alterar o valor, as regras de empréstimo (um escritor ou vários leitores) deixariam de valer.

## RefCell: a regra conferida ao rodar

Há casos em que o compilador não consegue provar que um empréstimo é seguro, mas você sabe que é. `RefCell<T>` move a regra de um escritor ou vários leitores para o momento em que o programa roda. `borrow()` empresta para ler e `borrow_mut()` para escrever, mesmo com o `RefCell` imutável; se a regra for quebrada, é um pânico em vez de um erro de compilação:

```rust,should_panic
use std::cell::RefCell;

fn main() {
    let saldo = RefCell::new(100);
    let leitura = saldo.borrow();
    *saldo.borrow_mut() -= 30;
    println!("{leitura}");
}
```

Junto com `Rc`, ele dá um valor com vários donos que todos podem alterar, um por vez:

```rust
use std::cell::RefCell;
use std::rc::Rc;

fn main() {
    let carrinho = Rc::new(RefCell::new(Vec::new()));
    let da_ana = Rc::clone(&carrinho);
    let do_rui = Rc::clone(&carrinho);

    da_ana.borrow_mut().push("café");
    do_rui.borrow_mut().push("pão");

    println!("{:?}", carrinho.borrow());
}
```

Use `RefCell` com parcimônia: cada erro que ele aceita compilar vira um pânico possível. Quando dá para reorganizar o código e deixar o compilador conferir, é melhor.

## Threads

Uma **thread** roda um pedaço do programa ao mesmo tempo que o resto. `thread::spawn` recebe uma closure e a roda numa thread nova; o `join` espera ela terminar e devolve o que a closure devolveu:

```rust
use std::thread;

fn main() {
    let numeros = vec![1, 2, 3, 4];
    let soma = thread::spawn(move || numeros.iter().sum::<i32>());
    println!("calculando ao mesmo tempo");
    println!("soma: {}", soma.join().unwrap());
}
```

O `move` não é enfeite. A thread nova pode continuar rodando depois que a função que a criou terminou, então uma referência emprestada da pilha dela poderia ficar solta. Sem o `move`, a closure só pegaria `numeros` emprestado, e o compilador recusa:

```rust,compile_fail,E0373
use std::thread;

fn main() {
    let numeros = vec![1, 2, 3, 4];
    let soma = thread::spawn(|| numeros.iter().sum::<i32>());
    println!("soma: {}", soma.join().unwrap());
}
```

A ordem em que threads diferentes imprimem não é garantida: duas execuções do mesmo programa podem intercalar as linhas de outro jeito.

## Mensagens entre threads

Um jeito de threads trabalharem juntas é mandar valores umas para as outras por um **canal**. `mpsc::channel()` devolve as duas pontas: quem envia (`tx`) e quem recebe (`rx`). Enviar um valor move a posse dele para o outro lado:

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

    let mut recebidos: Vec<i32> = rx.iter().collect();
    recebidos.sort();
    println!("{recebidos:?}");
}
```

Cada thread ganha um clone do `tx`. O `rx.iter()` entrega cada mensagem e termina quando todos os `tx` foram descartados; por isso o `drop(tx)` do original. A ordem de chegada varia, e o `sort` deixa a saída sempre igual.

## Estado compartilhado: Arc e Mutex

O outro jeito é várias threads usarem o mesmo valor. Duas peças fazem isso com segurança:

- `Mutex<T>` deixa uma thread de cada vez mexer no valor. `lock()` espera a vez e devolve um acesso exclusivo, que libera a trava quando sai de escopo.
- `Arc<T>` é o `Rc` para threads: a contagem de donos é feita com operações atômicas, que não se embaralham quando duas threads contam ao mesmo tempo.

```rust
use std::sync::{Arc, Mutex};
use std::thread;

fn main() {
    let contador = Arc::new(Mutex::new(0));
    let mut threads = Vec::new();

    for _ in 0..8 {
        let contador = Arc::clone(&contador);
        threads.push(thread::spawn(move || {
            for _ in 0..1000 {
                *contador.lock().unwrap() += 1;
            }
        }));
    }
    for t in threads {
        t.join().unwrap();
    }
    println!("{}", *contador.lock().unwrap());
}
```

O resultado é sempre 8000. Sem o `Mutex`, duas threads poderiam ler o mesmo valor, somar um e escrever o mesmo resultado, e contagens se perderiam. Em Rust esse programa sem trava nem compila.

## Send e Sync

O compilador sabe o que pode ir para outra thread por duas traits que ele implementa sozinho: `Send` (a posse pode passar para outra thread) e `Sync` (dá para compartilhar uma referência entre threads). Um `Rc` não é nenhuma das duas, porque a contagem dele não é atômica, e tentar mandá-lo para uma thread é um erro de compilação:

```rust,compile_fail,E0277
use std::rc::Rc;
use std::thread;

fn main() {
    let dado = Rc::new(5);
    let outra = Rc::clone(&dado);
    thread::spawn(move || println!("{outra}")).join().unwrap();
}
```

É o que se chama de *concorrência sem medo*: os erros clássicos de threads, como duas escritas ao mesmo tempo ou um dado liberado enquanto outra thread o usa, viram erros de compilação.

## Resumo

- `Box<T>` põe um valor no heap; é o que permite tipos recursivos.
- `Drop` roda no fim da vida de um valor; `drop(x)` antecipa esse fim.
- `Rc<T>` conta donos de um valor só de leitura; `RefCell<T>` confere os empréstimos ao rodar, com pânico se a regra quebrar.
- `thread::spawn(move || …)` roda numa thread nova; `join` espera o resultado.
- Canais (`mpsc`) mandam valores entre threads; `Arc<Mutex<T>>` compartilha um valor que todas podem alterar, uma de cada vez.
- `Send` e `Sync` deixam o compilador recusar o que não é seguro entre threads.
