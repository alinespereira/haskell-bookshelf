# Plano do projeto Bookshelf

Organizar o acervo pessoal de livros: o que cada usuário tem, onde está guardado, com quem está emprestado e o que já leu.

O vocabulário do domínio está em [`GLOSSARY.md`](../GLOSSARY.md). Este plano usa aqueles termos. As decisões difíceis de reverter estão em [`docs/adr/`](adr/).

## Fases

| Fase | Entrega | Situação |
|------|---------|----------|
| v1 | `bookshelf-core` (toda a lógica) + `bookshelf-tui` (interface no terminal) com persistência em arquivo JSON | planejada, em 4 etapas |
| v2 | `bookshelf-postgres`: repositório em PostgreSQL | depois da v1 |
| v3 | `bookshelf-api`: API web multiusuário com autenticação, contatos ligados e convites | depois da v2 |
| v4 | aplicação web sobre a API | a decidir |

## Modelo de domínio

Tudo pertence a um **usuário**. Na v1 existe um único usuário local fixo, mas o core já recebe o usuário em toda operação.

### Livro

| Campo | Obrigatório | Regras |
|-------|-------------|--------|
| id | sim | UUID gerado na aplicação |
| usuário | sim | dono do livro |
| título | sim | não vazio; espaços nas pontas removidos e internos reduzidos a um; comparado sem diferenciar maiúsculas |
| autores | sim, ≥ 1 | cada um segue as regras do título; a ordem é mantida, e um autor repetido fica só na primeira vez, com a grafia dela |
| ISBN | não | dígito verificador validado; ISBN-10 convertido e guardado como ISBN-13 |
| ano | não | |
| tags | não | conjunto; cada uma não vazia, em minúsculas; espaços e hifens seguidos viram um hífen só, e os das pontas são removidos |
| status de leitura | sim | quero ler / lendo / lido / abandonado; padrão: quero ler |
| nota | não | 1 a 5, do livro (não da leitura) |
| observações | não | texto livre |
| estante | não | no máximo uma; é o lugar para onde o livro volta |
| coleção | não | no máximo uma |
| número do volume | não | só com coleção; pode ser fracionário (10.5) |
| posse | sim | tenho / emprestei / peguei emprestado / não tenho; padrão: tenho |
| empréstimo | não | contato e data opcional; só existe com posse emprestei ou peguei emprestado |
| data de cadastro | sim | definida pelo core ao criar |
| leituras | não | lista de leituras (abaixo) |

### Leitura

Uma leitura tem início opcional, fim opcional (ambos só com o dia) e uma observação. Uma leitura sem fim está em andamento. O **status de leitura não é derivado das leituras**, e o core não sincroniza nem valida um contra o outro ([ADR 0002](adr/0002-status-independente-das-leituras.md)).

### Estante, coleção, contato

- **Estante**: nome. Apagar uma estante deixa seus livros sem estante.
- **Coleção**: nome e total de volumes opcional. Apagar uma coleção deixa seus livros sem coleção e sem número de volume.
- **Contato**: nome. Apagar um contato tira o contato dos empréstimos e mantém a posse.

Os três são do usuário e cada um tem seu cadastro (criar, renomear, apagar).

### Regras do core

- **Possível duplicado**: ao criar ou editar, o core devolve os livros do acervo que parecem ser o mesmo. Quem decide salvar ou não é a interface. O critério:
  1. mesmo ISBN → possível duplicado;
  2. senão, se os dois têm coleção e número → possível duplicado quando coleção e número coincidem;
  3. senão → mesmo título e algum autor em comum.

  Na comparação de texto, maiúsculas, acentos e espaços extras são ignorados.
- **Volumes faltando** de uma coleção: os números sem livro com posse tenho ou emprestei. Com total de volumes, vai de 1 ao total. Sem total, são só as lacunas até o maior número presente. Um volume cadastrado como não tenho aparece como "faltando (desejado)". Volumes fracionários não criam lacunas.
- **Consulta**: busca por texto (título, autores, coleção), filtros por status, tag, estante (inclusive sem estante), coleção, posse e contato, e ordenação por título, autor, nota, data de cadastro ou coleção + volume.
- **Edição parcial**: uma única operação aplica um "patch" ao livro. Nos campos opcionais, o patch distingue "não mudar" de "limpar".

## Arquitetura

```
bookshelf-core        domínio, regras, consultas, interface do repositório,
                      repositórios em memória e em arquivo JSON
bookshelf-tui         interface brick; depende só do core
bookshelf-postgres    (v2) repositório PostgreSQL
bookshelf-api         (v3) API web
```

- **Build**: stack, com vários pacotes num `stack.yaml`. O core não pode depender de brick, de banco nem de HTTP, e a separação em pacotes faz o compilador garantir isso.
- **Repositório**: um record de funções por entidade (livros, estantes, coleções, contatos) ([ADR 0004](adr/0004-repositorio-como-record-de-funcoes.md)). Há três implementações: em memória (testes), arquivo JSON (v1) e Postgres (v2). Cada implementação oferece um repositório **já restrito a um usuário** (do tipo `UserId -> BookRepo m`), então as funções do repositório não recebem o usuário. As consultas recebem a descrição do filtro, para que o Postgres possa executá-las em SQL.
- **Serviço**: as funções do core recebem o repositório do usuário e as dependências de efeito, e devolvem `Either` com erros de domínio (livro não encontrado, validação etc.).
- **Possível duplicado**: é uma consulta separada (`findPossibleDuplicates`). A interface chama essa consulta, pergunta ao usuário e só então chama a criação ou edição, que não checam duplicados. Um cliente que pule a consulta cria sem aviso, o que é aceitável porque a regra é só um aviso.
- **Comparação de texto**: uma única função de normalização (minúsculas, espaços colapsados, acentos removidos via decomposição NFD com `unicode-transforms`) é usada na busca e no critério de duplicado.
- **Data de cadastro**: instante em UTC (`UTCTime`), para ordenar corretamente livros cadastrados no mesmo dia; a TUI exibe só a data.
- **Efeitos injetados**: um relógio (data de cadastro, data sugerida ao iniciar ou terminar uma leitura) e um gerador de UUID ([ADR 0003](adr/0003-uuid-gerado-na-aplicacao.md)) são passados ao serviço. Nos testes, os dois são determinísticos.
- **Validação**: os campos são newtypes com smart constructors. Um valor de domínio já construído é sempre válido, e as interfaces só convertem texto em domínio através dessas funções.
- **JSON (v1)**: um arquivo por instalação, no diretório de dados XDG, com campo de versão do formato. A instância de um usuário só é usada por um processo de cada vez.

## TUI v1

| Tela | Conteúdo |
|------|----------|
| Lista | todos os livros, uma linha por livro (coleção e número quando houver); busca, filtros e ordenação escolhível |
| Formulário | criar e editar um livro, inclusive status, nota, estante, coleção/volume, posse e contato (com opção de criar um contato novo ali); ao salvar, mostra o diálogo de possível duplicado |
| Diálogo de duplicado | mostra os livros parecidos; salvar mesmo assim, cancelar (volta ao formulário com os dados) ou ir para o livro existente |
| Detalhe | todos os campos e as leituras do livro; adicionar, editar e remover leituras |
| Estantes | criar, renomear e apagar, com a quantidade de livros (ao apagar, confirma quantos ficam sem estante) |
| Coleções | criar, renomear, apagar e definir o total de volumes |
| Visão da coleção | volumes em ordem, faltando e desejados destacados, progresso (5 de 20, 3 lidos) |
| Contatos | criar, renomear e apagar, com a quantidade de empréstimos |

Status e nota mudam só pelo formulário; atalhos na lista ficam para depois.

## Testes

- **hspec**: regras de validação, ISBN, critério de duplicado, volumes faltando, consultas e serviço, rodando contra o repositório em memória, e ida e volta do arquivo JSON.
- **QuickCheck**: ida e volta do JSON e da normalização de ISBN para valores arbitrários; aplicar um patch vazio não muda o livro; um ISBN-10 e sua conversão para 13 são reconhecidos como duplicados.
- **Mesma bateria para todo repositório**: a suíte de comportamento do repositório deve ser escrita uma vez e rodada contra memória, JSON e, na v2, Postgres.
- A TUI é testada à mão.

## Roadmap da v1

Cada etapa termina com o app funcionando, testado e usável no dia a dia.

### Etapa 1: livros

- Projeto stack com `bookshelf-core` e `bookshelf-tui`.
- Tipos e validações do livro (sem estante, coleção, posse e leituras), ISBN, tags, status e nota.
- Repositório de livros (memória e JSON), relógio e UUID injetados.
- Serviço: criar, editar (patch), apagar, buscar e possível duplicado (critérios 1 e 3).
- TUI: lista com busca, filtros por status e tag, ordenação; formulário; diálogo de duplicado.

### Etapa 2: localizar (estantes, posse, contatos)

- Estante, posse, contato e empréstimo no domínio e nos repositórios; versão nova do formato JSON.
- Regras de apagar estante e contato.
- TUI: telas de estantes e contatos; filtros por estante, sem estante, posse e contato; campos novos e criação de contato no formulário.

### Etapa 3: coleções

- Coleção, número do volume, total de volumes, volumes faltando; critério 2 de duplicado.
- TUI: tela de coleções, visão da coleção, filtro e ordenação por coleção + volume; no diálogo de duplicado, "ir para o existente".

### Etapa 4: leituras

- Leituras no domínio e nos repositórios.
- TUI: tela de detalhe com as leituras; datas sugeridas pelo relógio.

## Depois da v1

- **v2 Postgres**: a mesma bateria de testes dos repositórios; restrições no banco (chaves estrangeiras, só um usuário dono). Ainda falta escolher a biblioteca (por exemplo, postgresql-simple ou hasql) e a ferramenta de migrações.
- **v3 API**: cadastro e autenticação de usuários; contatos ligados por convite ([ADR 0005](adr/0005-emprestimo-entre-contas-como-visao.md)); "emprestados a mim". Falta escolher o framework (por exemplo, servant ou scotty).

## Em aberto (decidir quando chegar a hora)

- Migrar os dados do JSON para o Postgres (um importador entre dois repositórios).
- Quais campos do livro do dono aparecem em "emprestados a mim" (observações e nota são pessoais).
- O que acontece com um empréstimo entre contas quando o convite é desfeito.
- Atalhos de teclado na lista, estatísticas, busca de dados por ISBN na internet, histórico de empréstimos.
