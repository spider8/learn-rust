<p align="center"><img src="docs/icon.png" width="160" alt="Ícone do Learn Rust"></p>

<h1 align="center">Learn Rust</h1>

<p align="center"><em>Rust com o compilador ao lado</em></p>

<p align="center"><a href="README.md">English</a> · <strong>Português</strong></p>

<p align="center">
Um app nativo para macOS para aprender Rust lendo capítulos curtos, rodando cada exemplo<br>
e resolvendo exercícios corrigidos por testes, com o rustc da sua máquina.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-26%2B-black?logo=apple" alt="macOS 26+">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/SwiftUI-Liquid%20Glass-0A84FF" alt="SwiftUI">
  <img src="https://img.shields.io/badge/Rust-edi%C3%A7%C3%A3o%202024-B7410E?logo=rust&logoColor=white" alt="Rust, edição 2024">
</p>

![Boas-vindas](docs/screenshots/pt-BR/welcome.png)

## O que tem dentro

- **25 capítulos**, de *Olá, compilador* até *Macros e Unsafe Rust*, cobrindo ownership, empréstimos, slices, structs, enums, coleções, erros, módulos, genéricos e traits, lifetimes, closures e iteradores, smart pointers, mutabilidade interior, concorrência, escrita de testes, revisão cumulativa, 5 projetos práticos, arquivos e JSON (`serde`), Clippy e Rustfmt, trait objects, `async`/`await` e Tokio, macros e Rust `unsafe`. São 179 blocos de Rust, 170 deles executáveis no app, incluindo os que não compilam de propósito, e 24 desenhos da pilha e do heap.
- **121 exercícios** de quatro tipos: **Faça compilar**, em que o arquivo vem quebrado e o compilador diz o que fazer; **Implemente**, em que você escreve funções (ou asserções que detectam implementações com defeito) até os 346 testes passarem; **Preveja**, em que você lê um programa e aposta no que o rustc vai fazer antes de ver; e **Refatore**, em que o código já funciona e precisa continuar funcionando sem uma palavra, como `clone` ou `len`.
- **Rascunho:** laboratório Rust com vários arquivos, **24 experimentos interativos e projetos Cargo completos** (básicos e `stdin`, memória e alocação, comparação de implementações, múltiplos arquivos e Cargo, e 5 projetos práticos), **21 exemplos dos capítulos**, aba **Entrada (`stdin`)**, perfis **Depuração/Release**, `// rustc --test` e suporte local a **Cargo**, **rustfmt** e **Clippy**.
- **Erros explicados:** os códigos mais comuns (E0382, E0384, E0308, E0502, E0038, E0133 e outros 22) trazem uma explicação curta no idioma escolhido, além da mensagem original e do `rustc --explain` completo.

O app inteiro existe em português e em inglês: interface, capítulos, exercícios, testes e explicações. O menu **Idioma** troca na hora, e cada idioma guarda o próprio progresso. Na primeira abertura o app usa o primeiro idioma de preferência do macOS (qualquer variante de português abre em português; o resto, em inglês). Nada sai da sua máquina: o app chama o `rustc` local.

## Capítulos

Cada capítulo é uma leitura em serifa, numa coluna estreita. Os blocos de Rust têm **Executar**: o rustc compila e roda o exemplo e a saída aparece embaixo, com o tempo de compilação e de execução. Os exemplos que não compilam de propósito têm **Compilar** e mostram o erro, que é o assunto do parágrafo. Qualquer exemplo pode ser aberto no Rascunho.

Nos capítulos de ownership, empréstimos, slices, coleções, lifetimes e smart pointers, desenhos mostram a pilha e o heap a cada passo: os quadros de cada função, os ponteiros como setas, a variável que perdeu a posse riscada e o bloco já devolvido. Um ponteiro para memória liberada aparece tracejado em vermelho, que é o que o compilador impede.

![Desenho da pilha e do heap: depois do push, a referência antiga aponta para memória liberada](docs/screenshots/pt-BR/memory.png)

![Capítulo Variáveis e mutabilidade, com um exemplo rodado e outro com erro](docs/screenshots/pt-BR/chapter.png)

## Exercícios

Cada exercício é um arquivo `.rs`. **⌘↩** compila o arquivo com os testes e roda cada teste num processo próprio, com prazo de 3 segundos. Quando o arquivo não compila, os testes nem rodam e o painel mostra os erros do compilador em ordem, cada um com um link para a linha. Quando um teste falha, o app mostra o valor esperado, o obtido, o pânico com a linha do seu arquivo e o que o seu código imprimiu.

![Exercício Tempo de forno, com um teste que estoura a subtração](docs/screenshots/pt-BR/exercise.png)

As dicas abrem uma de cada vez. A solução fica a um clique, com confirmação, e pode ser carregada no editor ou só comparada com a sua.

| Capítulo | Exercício | Tipo | O que pratica |
| --- | --- | --- | --- |
| 1 | Olá, compilador | Faça compilar | ler o erro e seguir o `help` |
| 1 | Ficha de cadastro | Implemente | `format!`, casas decimais e alinhamento |
| 1 | Cabe na coluna? | Preveja | largura mínima em format! |
| 2 | Mutável por escolha | Faça compilar | `let mut` e o E0384 |
| 2 | Texto que vira número | Faça compilar | sombreamento |
| 2 | Pontos por acerto | Faça compilar | `const` com tipo explícito |
| 2 | Dois nomes iguais | Preveja | sombreamento e escopo |
| 3 | Um ponto e vírgula a mais | Faça compilar | expressões e o E0308 |
| 3 | Tempo de forno | Implemente | constantes e `saturating_sub` |
| 3 | Porcentagem arredondada | Implemente | `as`, divisão inteira e arredondamento |
| 3 | Controle de volume | Implemente | `u8`, saturação e estouro |
| 3 | Divisão com resto | Implemente | tuplas como retorno |
| 3 | Quando converter? | Preveja | divisão inteira antes do cast |
| 3 | Área sem reatribuir | Refatore | expressão de retorno |
| 4 | Número como condição | Preveja | o `if` só aceita `bool` |
| 4 | O valor do loop | Preveja | `break` com valor |
| 4 | Sequência de Collatz | Implemente | `while` e `if` como expressão |
| 4 | Fibonacci com laço | Implemente | `for` com intervalo, sem recursão exponencial |
| 4 | As duas pontas | Refatore | intervalo inclusivo |
| 4 | Revisão · Tarifa por faixa | Implemente | função, condição e tupla |
| 5 | Cópia ou move | Preveja | tipos `Copy` e o `String` |
| 5 | Tuplas que copiam e que movem | Preveja | `Copy` em tuplas |
| 5 | A posse de volta | Faça compilar | move para a função e de volta, E0382 |
| 5 | Medir e devolver | Implemente | devolver a posse numa tupla |
| 5 | Um array grande | Preveja | Copy em arrays |
| 6 | Emprestar para ler e para alterar | Faça compilar | `&` e `&mut` como parâmetros |
| 6 | O empréstimo já acabou? | Preveja | o empréstimo dura até o último uso |
| 6 | Olhar e mexer ao mesmo tempo | Faça compilar | E0502 |
| 6 | Dois escritores | Faça compilar | E0499 |
| 6 | Emprestar em vez de copiar | Refatore | trocar `clone` por referências |
| 7 | Primeira e última palavra | Implemente | devolver uma `&str` de dentro do texto |
| 7 | Corte no acento | Preveja | intervalos contam bytes, não letras |
| 7 | O meio da lista | Implemente | slices de arrays e listas curtas |
| 7 | Aceitar os dois | Faça compilar | `&str` em vez de `&String` nos parâmetros |
| 7 | O tamanho do café | Preveja | bytes e caracteres |
| 7 | Recorte sem alocar | Refatore | slice de texto |
| 8 | Retângulos | Implemente | `impl`, `&self`, funções associadas e `Self` |
| 8 | Imprimir e comparar | Faça compilar | `#[derive(Debug, PartialEq)]` |
| 8 | O resto de outro | Preveja | `..outra` move os campos que não são `Copy` |
| 8 | Conta em centavos | Implemente | `&mut self` e formatação com `{:02}` |
| 9 | Semáforo | Implemente | `enum` simples e `match` |
| 9 | Faixas que se cruzam | Preveja | o primeiro braço que serve |
| 9 | Área de cada forma | Implemente | variantes com dados e padrões |
| 9 | A variante nova | Faça compilar | E0004: `match` precisa cobrir tudo |
| 9 | Divisão que pode faltar | Implemente | `Option` no lugar de null |
| 9 | Pontos opcionais | Refatore | padrões de Option |
| 10 | Quarto da fila | Preveja | `get` devolve `Option`, o índice entra em pânico |
| 10 | Média e mediana | Implemente | `Vec`, ordenação e `Option<f64>` |
| 10 | Contar palavras | Implemente | `HashMap` e `entry` |
| 10 | Ao contrário | Implemente | `chars()` e letras de vários bytes |
| 10 | Sem contar posições | Refatore | `for` sobre `&v` e `&mut v` |
| 10 | Limpar a fila | Refatore | Vec::retain |
| 11 | Para no primeiro erro | Preveja | o `?` sai da função |
| 11 | Ler uma porta | Implemente | `Result` com um enum de erro |
| 11 | ? sem Result | Faça compilar | E0277: o `?` precisa de um `Result` para devolver |
| 11 | Somar linha a linha | Implemente | o operador `?` |
| 11 | O padrão também roda? | Preveja | avaliação de unwrap_or |
| 11 | O caminho curto | Refatore | propagação com ? |
| 11 | Revisão · Linha de pedido | Implemente | slice, tupla e Result |
| 12 | Quem é quem | Preveja | `self`, `super` e `crate` |
| 12 | Placar fechado | Faça compilar | E0624: métodos privados |
| 12 | Termômetro | Implemente | campo privado que garante uma regra |
| 13 | Maior e menor de qualquer coisa | Implemente | funções genéricas com `PartialOrd` |
| 13 | Padrão ou próprio | Preveja | o método da implementação vence o padrão |
| 13 | Bichos que se apresentam | Implemente | implementar uma trait e trocar o método padrão |
| 13 | Ponto na tela | Faça compilar | implementar `Display` |
| 13 | Converter o erro | Faça compilar | E0277: o `?` converte o erro com `From` |
| 13 | Ampliar sem cast | Refatore | From e conversão sem perda |
| 14 | A mais longa | Faça compilar | E0106: dizer de onde vem a referência |
| 14 | Escopo curto | Preveja | o resultado vale o tempo do mais curto |
| 14 | Ligado demais | Faça compilar | E0597: ligar só o parâmetro de onde a saída vem |
| 14 | Palavras de uma frase | Implemente | struct com lifetime |
| 15 | Closure que altera | Faça compilar | E0596: chamar uma closure `FnMut` |
| 15 | Quando o map roda | Preveja | iteradores são preguiçosos |
| 15 | Notas da turma | Implemente | `filter`, `map`, `count`, `sum` e `collect` |
| 15 | Contagem regressiva | Implemente | implementar `Iterator` |
| 15 | Sem laços | Refatore | `map`, `filter`, `collect` e `all` no lugar do `for` |
| 15 | Pare no primeiro | Refatore | busca preguiçosa |
| 15 | Revisão · Pódio | Implemente | lifetimes, tuplas e iteradores |
| 16 | Pasta dentro de pasta | Faça compilar | E0072: tipo recursivo precisa de `Box` |
| 16 | Lista encadeada | Implemente | `Box` num tipo recursivo |
| 16 | Quantos donos | Preveja | `Rc` conta os donos |
| 16 | Um dono temporário | Preveja | Weak e upgrade |
| 16 | Atalhos válidos | Implemente | Weak::upgrade e filter_map |
| 17 | O leitor ainda está aqui | Preveja | RefCell e duração da guarda |
| 17 | Liberar a guarda | Refatore | escopo de RefMut |
| 17 | Virada de turno | Implemente | Cell::replace |
| 17 | Tentar sem pânico | Implemente | try_borrow_mut |
| 18 | Levar para a thread | Faça compilar | E0373: `move` na closure da thread |
| 18 | Dividir o trabalho | Implemente | `spawn`, `JoinHandle`, `join` e `Arc<Mutex<T>>` |
| 18 | O último remetente | Preveja | mensagens pendentes em mpsc |
| 18 | A última mensagem | Implemente | encerramento de um canal |
| 18 | Dobro em outra thread | Implemente | spawn, move e JoinHandle |
| 19 | O caso que escapa | Preveja | limites e assert_eq! |
| 19 | Testar a capacidade | Implemente | assert! e casos de limite |
| 19 | Testar os limites | Implemente | assert_eq! em fronteiras |
| 19 | Retorno e estado | Implemente | efeito colateral em &mut Vec |
| 19 | Distinguir os erros | Implemente | asserções sobre Result |
| 20 | Ler uma leitura | Implemente | slices, enum de erro e Result |
| 20 | Totais por estação | Implemente | BTreeMap, i64 e ordenação |
| 20 | Filtrar e destacar | Implemente | lifetimes, iteradores e Option |
| 20 | Relatório completo | Implemente | revisão cumulativa do curso |
| 21 | Projeto · Calculadora | Implemente | parser recursivo, precedência e Result |
| 21 | Projeto · Sistema bancário | Implemente | invariantes, centavos em i64 e transferências atômicas |
| 21 | Projeto · Analisador de texto | Implemente | Unicode, HashMap e ordenação determinística |
| 21 | Projeto · Gerenciador de tarefas | Implemente | CRUD em memória e serialização textual |
| 21 | Projeto · Processador paralelo | Implemente | threads em lote, JoinHandle e agregação ordenada |
| 22 | Juntar um caminho absoluto | Preveja | Path::join com raiz |
| 22 | Salvar e ler configuração | Implemente | std::fs, Path e BTreeMap |
| 22 | Serializar para JSON | Implemente | escape de strings e formato JSON |
| 22 | No estilo do Clippy | Refatore | is_empty e sem clone desnecessário |
| 23 | O peso do dyn | Preveja | ponteiro gordo de Box<dyn Trait> |
| 23 | Tornar compatível com dyn | Faça compilar | compatibilidade com dyn e E0038 |
| 23 | Fila heterogênea de regras | Implemente | Vec<Box<dyn Trait>> e polimorfismo |
| 24 | Um futuro que ninguém esperou | Preveja | execução preguiçosa de async fn |
| 24 | Implementar um Future | Implemente | Future, Pin e Poll |
| 24 | Juntar dois futuros | Implemente | combinador join em Future |
| 25 | A macro muda minha variável? | Preveja | higiene em macro_rules! |
| 25 | Macro para HashMap | Implemente | macro_rules! com repetições |
| 25 | Ler através de um ponteiro cru | Faça compilar | ponteiros crus e E0133 |
| 25 | Troca segura sobre unsafe | Implemente | invariantes de segurança e ptr::swap |

Num exercício **Preveja**, o programa é só leitura. Depois de responder, o app mostra se acertou, explica por quê e compila o programa de verdade, com a saída ou o erro do rustc ao lado da explicação. Num **Refatore**, as palavras proibidas (fora de comentários e textos entre aspas) recusam a resposta antes de compilar, com a linha de cada uma.

![Exercício de previsão respondido errado, com a explicação e o erro E0382](docs/screenshots/pt-BR/predict.png)

## Rascunho

![Rascunho com o erro E0382](docs/screenshots/pt-BR/playground.png)

O Rascunho executa projetos de um ou vários arquivos via `rustc` ou **Cargo**, em **Depuração** (onde estouro de inteiro e índice fora do vetor viram `panic!`) ou **Release** (com otimizações ativadas para comparar implementações). Use a barra de abas para criar módulos `.rs`, editar o `Cargo.toml`, formatar com `rustfmt`, analisar com `cargo clippy` ou exportar uma pasta de projeto Cargo; use a aba **Entrada (`stdin`)** para enviar dados à entrada padrão; aperte **⌘↩** para executar e **⇧⌘↩** para rodar testes (`rustc --test` ou `cargo test`). O painel traz 24 experimentos interativos e projetos práticos completos por categoria além dos 21 exemplos dos capítulos. A execução é interrompida depois de 5 segundos e o projeto fica salvo entre sessões.

## Como rodar

Requisitos: macOS 26 ou mais novo, Xcode 26 (ou o toolchain do Swift 6.2) e o Rust instalado pelo [rustup](https://rustup.rs):

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

O app procura o `rustc` em `$CARGO_HOME/bin`, `~/.cargo/bin`, `/opt/homebrew/bin` e `/usr/local/bin`. Sem ele, os capítulos continuam legíveis, e as boas-vindas mostram como instalar e um botão para procurar de novo. Para ligar o executável, o rustc usa o `cc` das Command Line Tools do Xcode.

```bash
git clone https://github.com/spider8/learn-rust.git
```

```bash
cd learn-rust && ./build.sh run
```

O `build.sh` compila em release, compila o ícone e monta `build/Learn Rust.app`. Com `run`, ele também abre o app. Dá para abrir direto numa tela, por exemplo `./build.sh run -route exercise:forno` ou `-route chapter:variaveis`. Os outros argumentos estão no cabeçalho do `build.sh`: `-lang en` ou `-lang pt` (abre num idioma só nesta execução, sem mudar o escolhido no menu), `-appearance light`, `-window 1160x680`, `-test solution` (roda os testes ao abrir, sem gravar no progresso) e `-toolchain missing` (finge que o Rust não está instalado).

A janela precisa de pelo menos 1160 × 732 pt com a barra lateral e o painel abertos.

O progresso (código de cada exercício, dicas abertas, capítulos lidos e o Rascunho) fica em `~/Library/Application Support/LearnRust/`, em `progresso.json` para o português e `progress-en.json` para o inglês. O menu **Learn Rust › Zerar o progresso…** apaga, depois de confirmar, o progresso do idioma em uso.

### Testes

```bash
swift test
```

Os 48 testes (alguns repetidos para cada exercício ou idioma), com o rustc instalado, conferem nos dois idiomas que:

- a solução de cada exercício passa em todos os testes, e o código inicial não passa (nos exercícios **Implemente** ele compila e falha; nos **Faça compilar** ele não compila, e o código de erro que o exercício cita é o que o rustc dá; nos **Refatore** ele usa a palavra proibida);
- 105 respostas erradas plausíveis por idioma falham em pelo menos um teste ou são recusadas;
- a resposta certa de cada **Preveja** é o que o rustc faz com o programa: o mesmo erro, a mesma saída ou o mesmo pânico;
- cada exemplo dos capítulos faz o que o texto diz: compila e roda sem avisos, não compila (com o código de erro que o texto cita), entra em pânico ou avisa, conforme a marca do bloco;
- todo desenho de memória dos capítulos se lê sem erro, e todo título de seção é de segundo nível;
- um laço infinito é interrompido, tanto num programa quanto num teste, e a saída de um processo chega inteira, sem esperar por um processo filho que ficou rodando;
- erros, pânicos, `assert_eq!` e o que o teste imprimiu são lidos da saída do rustc;
- o inglês e o português têm os mesmos capítulos, seções, exemplos (com as mesmas marcas), exercícios, testes, dicas e respostas das previsões, e nenhum dos dois ficou com frases do outro idioma;
- o idioma da primeira abertura sai das preferências do macOS, e o glossário de erros tem as mesmas entradas nos dois idiomas.

Sem o rustc, os testes que dependem dele são pulados.

## Atalhos

| Atalho | Ação |
| --- | --- |
| ⌘↩ | Testar o exercício (ou responder, num **Preveja**), ou executar o Rascunho |
| ⇧⌘↩ | Rodar testes no Rascunho (`rustc --test` ou `cargo test`) |
| ⌘[ e ⌘] | Exercício anterior e próximo |
| ⌥⌘0 | Mostrar ou esconder o painel |
| ⌘+, ⌘− e ⌘0 | Aumentar, diminuir e voltar o tamanho do texto |

## Organização

```
Sources/RustCore/      núcleo sem interface: acha o rustc, compila, roda e lê a saída
  Toolchain.swift        onde está o rustc e com que ambiente chamá-lo
  RustRunner.swift       testes de exercício e execução do Rascunho (rustc e Cargo) e dos exemplos
  PlaygroundProject.swift projeto multiarquivo, exportação Cargo e 19 experimentos bilíngues
  PlaygroundProjects.swift 5 projetos práticos completos em Cargo (calculadora, banco, analisador, tarefas, processador paralelo)
  Diagnostic.swift       os erros e avisos do --error-format=json
  ErrorGlossary.swift    explicações dos erros mais comuns, em português e em inglês
  Course.swift           capítulos e exercícios lidos de Resources/<idioma>/
  AppLanguage.swift      os dois idiomas e qual usar ao abrir
  MemoryDiagram.swift    o formato dos desenhos de pilha e heap
  Highlighter.swift      destaque de sintaxe de Rust
Sources/LearnRust/     o app em SwiftUI
Resources/pt/, en/     o curso em cada idioma, com os mesmos ids:
  chapters/              os capítulos em Markdown e o índice
  exercises/             cada exercício: enunciado, código inicial, solução e testes
Tests/RustCoreTests/   testes do núcleo e respostas erradas de cada exercício (WrongAnswers/pt e en)
Icon/                  o ícone em camadas (Icon Composer) e o script que o compila
```

Os blocos de código dos capítulos (iguais nos dois idiomas) seguem as marcas do mdBook: `rust` roda, `rust,playground` também inclui o exemplo na lista do Rascunho, `rust,compile_fail` não compila de propósito, `rust,should_panic` entra em pânico, `rust,ignore` só aparece. Há uma marca a mais, `rust,aviso`, para os exemplos que existem para mostrar um aviso do compilador, e o código do erro esperado pode vir junto: `rust,compile_fail,E0382`.

Um bloco ` ```memoria ` vira desenho. Uma linha sem recuo abre um quadro da pilha (o nome da função) ou o `heap`; as linhas recuadas são `nome: valor`, onde o valor é um texto, `movido` (ou `moved`) ou `-> alvo nota`, e o alvo é um bloco do heap, uma célula dele contando do zero (`a[4]`, para uma slice que começa no meio) ou `quadro.variável`. No heap, `id: [c é l u l a s]` ou `id: liberado` (ou `freed`). Uma linha `--- título` começa um novo passo.

```
main
  nome: -> a  len 6, cap 6
heap
  a: [F e r r i s]
```

## Licença

MIT. Os textos e exercícios são originais. A ordem dos assuntos segue a do [livro oficial](https://doc.rust-lang.org/book/), e a ideia dos exercícios do tipo **Faça compilar** vem do [Rustlings](https://github.com/rust-lang/rustlings) (MIT).
