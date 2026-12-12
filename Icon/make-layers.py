# Gera as camadas do ícone: um empréstimo desenhado como no livro do Rust. Uma variável na
# pilha (em cima, à esquerda) guarda um ponteiro, e a seta leva ao valor no heap (embaixo).
# Uso: python3 Icon/make-layers.py  (grava em Icon/AppIcon.icon/Assets)
from pathlib import Path


def svg(body):
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">\n'
        + body
        + "</svg>\n"
    )


HEAP_X, HEAP_Y, HEAP_W, HEAP_H = 250, 560, 524, 200
CELLS = 4

layers = {
    # A variável na pilha: uma caixa com o ponto de onde sai o ponteiro.
    "pilha": (
        '  <rect x="250" y="250" width="290" height="170" rx="40" fill="#FFE6D6"/>\n'
        '  <circle cx="395" cy="335" r="34" fill="#9A3412"/>\n'
    ),
    # O valor no heap: uma fileira de bytes.
    "heap": (
        f'  <rect x="{HEAP_X}" y="{HEAP_Y}" width="{HEAP_W}" height="{HEAP_H}" rx="40" fill="#FFF5EE"/>\n'
        + "".join(
            f'  <line x1="{HEAP_X + HEAP_W * i / CELLS:.0f}" y1="{HEAP_Y + 34}" '
            f'x2="{HEAP_X + HEAP_W * i / CELLS:.0f}" y2="{HEAP_Y + HEAP_H - 34}" '
            'stroke="#E9B79A" stroke-width="16" stroke-linecap="round"/>\n'
            for i in range(1, CELLS)
        )
    ),
    # O ponteiro: do ponto na pilha, para a direita e para baixo, até o começo do heap.
    "ponteiro": (
        '  <path d="M395 335 L640 335 Q680 335 680 375 L680 470" fill="none" stroke="#FFFFFF" '
        'stroke-width="44" stroke-linecap="round" stroke-linejoin="round"/>\n'
        '  <path d="M610 455 L750 455 L680 540 Z" fill="#FFFFFF" stroke="#FFFFFF" stroke-width="18" '
        'stroke-linejoin="round"/>\n'
    ),
}

out = Path(__file__).parent / "AppIcon.icon" / "Assets"
out.mkdir(parents=True, exist_ok=True)
for name, body in layers.items():
    (out / f"{name}.svg").write_text(svg(body))
    print(name, "ok")
