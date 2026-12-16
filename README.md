# Cafezinho ☕

![Animação: um clique na xícara e a tela do Mac fica acordada](docs/cafezinho.gif)

App de barra de menu para macOS que mantém a tela acordada, como `caffeinate -d`.

- **Clique esquerdo** na xícara: liga ou desliga.
- **Clique direito** (ou Ctrl+clique): abre o menu.

Xícara cheia com fumaça: ligado. Só o contorno, sem fumaça: desligado.

## Instalar

Precisa do macOS 11 ou mais novo e das Command Line Tools (`xcode-select --install`).

```bash
./build.sh
```

O script compila, fecha o Cafezinho se estiver aberto, substitui a versão em
`/Applications` e abre a nova.

## Arquivos

| Arquivo | O que é |
|---|---|
| `Cafezinho.swift` | o app |
| `icone.swift` | desenha a logo e gera `AppIcon.icns` |
| `build.sh` | compila e instala |

## Licença

[MIT](LICENSE)
