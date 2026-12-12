<p align="center"><img src="docs/icon.png" width="160" alt="Ícone do Learn Rust"></p>

<h1 align="center">Learn Rust</h1>

<p align="center"><em>Rust com o compilador ao lado</em></p>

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

![Boas-vindas](docs/screenshots/boas-vindas.png)

## O que tem dentro

- **3 capítulos**, por enquanto: *Olá, compilador*, *Variáveis e mutabilidade* e *Tipos, funções e expressões*. São 28 exemplos que rodam ali mesmo, incluindo os que não compilam de propósito.
- **10 exercícios** com 46 testes. Há dois tipos: **Faça compilar**, em que o arquivo vem quebrado e o compilador diz o que fazer, e **Implemente**, em que você escreve as funções até os testes passarem.
- **Rascunho:** um `main.rs` só seu, para testar ideias e ler os erros do compilador com calma.
- **Erros explicados:** os códigos mais comuns (E0382, E0384, E0308, E0502 e outros 14) trazem uma explicação curta em português, além da mensagem original e do `rustc --explain` completo.

Todo o conteúdo está em português. Nada sai da sua máquina: o app chama o `rustc` local.

## Capítulos

Cada capítulo é uma leitura em serifa, numa coluna estreita. Os blocos de Rust têm **Executar**: o rustc compila e roda o exemplo e a saída aparece embaixo, com o tempo de compilação e de execução. Os exemplos que não compilam de propósito têm **Compilar** e mostram o erro, que é o assunto do parágrafo. Qualquer exemplo pode ser aberto no Rascunho.

![Capítulo Variáveis e mutabilidade, com um exemplo rodado e outro com erro](docs/screenshots/capitulo.png)

## Exercícios

Cada exercício é um arquivo `.rs`. **⌘↩** compila o arquivo com os testes e roda cada teste num processo próprio, com prazo de 3 segundos. Quando o arquivo não compila, os testes nem rodam e o painel mostra os erros do compilador em ordem, cada um com um link para a linha. Quando um teste falha, o app mostra o valor esperado, o obtido, o pânico com a linha do seu arquivo e o que o seu código imprimiu.

![Exercício Tempo de forno, com um teste que estoura a subtração](docs/screenshots/exercicio.png)

As dicas abrem uma de cada vez. A solução fica a um clique, com confirmação, e pode ser carregada no editor ou só comparada com a sua.

| Capítulo | Exercício | Tipo | O que pratica |
| --- | --- | --- | --- |
| 1 | Olá, compilador | Faça compilar | ler o erro e seguir o `help` |
| 1 | Ficha de cadastro | Implemente | `format!`, casas decimais e alinhamento |
| 2 | Mutável por escolha | Faça compilar | `let mut` e o E0384 |
| 2 | Texto que vira número | Faça compilar | sombreamento |
| 2 | Pontos por acerto | Faça compilar | `const` com tipo explícito |
| 3 | Um ponto e vírgula a mais | Faça compilar | expressões e o E0308 |
| 3 | Tempo de forno | Implemente | constantes e `saturating_sub` |
| 3 | Porcentagem arredondada | Implemente | `as`, divisão inteira e arredondamento |
| 3 | Controle de volume | Implemente | `u8`, saturação e estouro |
| 3 | Divisão com resto | Implemente | tuplas como retorno |

## Rascunho

![Rascunho com o erro E0382](docs/screenshots/rascunho.png)

O Rascunho compila `main.rs` em modo de depuração, como o `cargo run`: estouro de inteiro e índice fora do vetor viram `panic!`. Só a biblioteca padrão está disponível, a entrada chega vazia e o programa é interrompido depois de 5 segundos. O código fica salvo entre uma abertura e outra.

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

O `build.sh` compila em release, compila o ícone e monta `build/Learn Rust.app`. Com `run`, ele também abre o app. Dá para abrir direto numa tela, por exemplo `./build.sh run -route exercise:forno` ou `-route chapter:variaveis`. Os outros argumentos estão no cabeçalho do `build.sh`: `-appearance light`, `-window 1160x680`, `-test solution` (roda os testes ao abrir, sem gravar no progresso) e `-toolchain missing` (finge que o Rust não está instalado).

A janela precisa de pelo menos 1160 × 732 pt com a barra lateral e o painel abertos.

O progresso (código de cada exercício, dicas abertas, capítulos lidos e o Rascunho) fica em `~/Library/Application Support/LearnRust/progresso.json`. O menu **Learn Rust › Zerar o progresso…** apaga tudo depois de confirmar.

### Testes

```bash
swift test
```

Os 19 testes, com o rustc instalado, conferem que:

- a solução de cada exercício passa em todos os testes, e o código inicial não passa (nos exercícios **Implemente** ele compila e falha; nos **Faça compilar** ele não compila);
- 15 respostas erradas plausíveis falham em pelo menos um teste;
- cada exemplo dos capítulos faz o que o texto diz: compila e roda sem avisos, não compila, entra em pânico ou avisa, conforme a marca do bloco;
- um laço infinito é interrompido, tanto num programa quanto num teste;
- erros, pânicos, `assert_eq!` e o que o teste imprimiu são lidos da saída do rustc.

Sem o rustc, os testes que dependem dele são pulados.

## Atalhos

| Atalho | Ação |
| --- | --- |
| ⌘↩ | Testar o exercício, ou executar o Rascunho |
| ⌘[ e ⌘] | Exercício anterior e próximo |
| ⌥⌘0 | Mostrar ou esconder o painel |
| ⌘+, ⌘− e ⌘0 | Aumentar, diminuir e voltar o tamanho do texto |

## Organização

```
Sources/RustCore/      núcleo sem interface: acha o rustc, compila, roda e lê a saída
  Toolchain.swift        onde está o rustc e com que ambiente chamá-lo
  RustRunner.swift       testes de exercício e execução do Rascunho e dos exemplos
  Diagnostic.swift       os erros e avisos do --error-format=json
  ErrorGlossary.swift    explicações em português dos erros mais comuns
  Course.swift           capítulos e exercícios lidos de Resources/
  Highlighter.swift      destaque de sintaxe de Rust
Sources/LearnRust/     o app em SwiftUI
Resources/chapters/    os capítulos em Markdown e o índice
Resources/exercises/   cada exercício: enunciado, código inicial, solução e testes
Tests/RustCoreTests/   testes do núcleo e respostas erradas de cada exercício
Icon/                  o ícone em camadas (Icon Composer) e o script que o compila
```

Os blocos de código dos capítulos seguem as marcas do mdBook: `rust` roda, `rust,compile_fail` não compila de propósito, `rust,should_panic` entra em pânico, `rust,ignore` só aparece. Há uma marca a mais, `rust,aviso`, para os exemplos que existem para mostrar um aviso do compilador.

## Licença

MIT. Os textos e exercícios são originais. A ordem dos assuntos segue a do [livro oficial](https://doc.rust-lang.org/book/), e a ideia dos exercícios do tipo **Faça compilar** vem do [Rustlings](https://github.com/rust-lang/rustlings) (MIT).
