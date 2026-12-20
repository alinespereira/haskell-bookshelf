# Bookshelf

Organização pessoal de livros: o que cada pessoa tem, onde está guardado e o que ela já leu.

## Pessoas

**Usuário**:
A pessoa dona de um acervo.
_Evitar_: conta, leitor, dono

**Contato**:
Alguém, pessoa ou instituição, na agenda de um usuário, com quem ele empresta ou de quem pega livros. Um contato pode estar ligado a outro usuário.
_Evitar_: pessoa, leitor, amigo

## Acervo e localização

**Acervo**:
O conjunto de todos os livros que um usuário cadastrou, tenha ele cada livro ou não.
_Evitar_: biblioteca, estante, bookshelf, coleção

**Livro**:
Um item do acervo de um usuário, com seus dados bibliográficos, sua situação de leitura, sua posse e sua localização. Livros iguais de usuários diferentes são livros distintos.
_Evitar_: obra, exemplar, item, título

**Estante**:
Um móvel físico, identificado por um nome, onde o usuário guarda livros.
_Evitar_: prateleira, local, shelf

**Sem estante**:
A situação de um livro que não está em nenhuma estante (um e-book, um livro desejado, um livro ainda por guardar).

**Posse**:
A relação do usuário com o livro físico ou digital. Os valores são:
- **Tenho**: é do usuário e está com ele.
- **Emprestei**: é do usuário, mas está com outra pessoa.
- **Peguei emprestado**: é de outra pessoa (amigo, biblioteca) e está com o usuário.
- **Não tenho**: está no acervo só como desejo ou registro de leitura.

_Evitar_: emprestado (sem dizer em que sentido), propriedade, disponibilidade

**Empréstimo**:
A situação atual de um livro com posse Emprestei ou Peguei emprestado: com qual contato ele está e, opcionalmente, desde quando. Termina quando o livro é devolvido; não fica histórico.
_Evitar_: locação, cessão

## Coleções

**Coleção**:
Uma sequência nomeada de livros que formam um conjunto, como os volumes de um mangá ou de uma série.
_Evitar_: série, saga, grupo, tag

**Número do volume**:
A posição de um livro dentro da sua coleção; pode ser fracionário (10.5).
_Evitar_: índice, ordem

**Total de volumes**:
Quantos volumes a coleção tem ao todo, se o usuário souber; com ele dá para ver os volumes faltando além das lacunas.

**Volume faltando**:
Um número de volume da coleção para o qual o acervo não tem livro.

## Entre usuários

**Contato ligado**:
Um contato que corresponde a outro usuário, depois que esse usuário aceitou o convite.
_Evitar_: amigo, seguidor, conexão

**Convite**:
O pedido de um usuário para ligar um de seus contatos à conta de outro usuário. A ligação só existe depois que o convidado aceita.

**Emprestados a mim**:
Os livros de outros usuários que eles emprestaram a um contato ligado a mim. Eu os vejo, mas não fazem parte do meu acervo e só o dono os altera.
_Evitar_: livros compartilhados

## Leitura

**Status de leitura**:
A situação atual do livro para o usuário: quero ler, lendo, lido ou abandonado. É informado pelo usuário e não é derivado das leituras.
_Evitar_: estado, progresso

**Leitura**:
Um registro de uma vez em que o usuário leu (ou está lendo) um livro, com início e fim opcionais e uma observação. Uma leitura sem fim está em andamento.
_Evitar_: sessão, releitura

**Nota**:
A avaliação de 1 a 5 que o usuário dá a um livro, independentemente de quantas vezes o leu.
_Evitar_: rating, avaliação, estrelas

**Tag**:
Uma etiqueta livre que o usuário põe num livro para agrupá-lo (ficção, trabalho).
_Evitar_: categoria, gênero, rótulo

## Cadastro

**Possível duplicado**:
Um livro já existente no acervo que parece ser o mesmo que está sendo cadastrado: mesmo ISBN; ou, quando ambos estão numa coleção com número, mesma coleção e número; ou, fora disso, mesmo título com algum autor em comum. O usuário decide se cadastra mesmo assim.
_Evitar_: conflito, repetido

## Relações

- Um **Usuário** tem exatamente um **Acervo**, e um **Acervo** tem muitos **Livros**
- Um **Usuário** tem suas próprias **Estantes**, **Coleções** e **Contatos**
- Um **Livro** está em no máximo uma **Estante**
- Um **Livro** pertence a no máximo uma **Coleção**, e pode ter um **Número do volume** nela
- Apagar uma **Estante** ou **Coleção** não apaga seus **Livros**: eles ficam **Sem estante** ou sem coleção
- A **Estante** de um livro continua a mesma enquanto ele está emprestado: é o lugar para onde ele volta
- Apagar um **Contato** não apaga nem altera a **Posse** dos livros: eles só deixam de dizer com quem estão
- Um **Livro** tem zero ou mais **Leituras**, um **Status de leitura**, no máximo uma **Nota** e zero ou mais **Tags**
