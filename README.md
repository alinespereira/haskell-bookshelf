# Bookshelf

Organização pessoal de livros: o que você tem, onde está guardado, com quem está emprestado e o que já leu.

- Vocabulário do domínio: [`GLOSSARY.md`](GLOSSARY.md)
- Plano e roadmap: [`docs/PLAN.md`](docs/PLAN.md)
- Decisões de arquitetura: [`docs/adr/`](docs/adr/)

## Estrutura

| Pacote | Conteúdo |
|--------|----------|
| `bookshelf-core` | domínio, regras e repositórios (sem dependência de interface) |
| `bookshelf-tui` | interface de terminal (executável `bookshelf`) |

## Comandos

Requer [stack](https://docs.haskellstack.org/) (ele instala o GHC do snapshot na primeira vez).

```bash
stack build
```

```bash
stack test
```

```bash
stack run bookshelf
```
