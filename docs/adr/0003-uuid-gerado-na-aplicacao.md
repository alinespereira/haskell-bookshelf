# IDs são UUIDs gerados na aplicação

Usuários, livros, estantes, coleções e contatos são identificados por UUIDs gerados pelo core (por um gerador injetado), e não por inteiros atribuídos pelo armazenamento. Assim os IDs não dependem de onde os dados estão: os registros do arquivo JSON continuam válidos ao migrar para o Postgres, os testes geram IDs determinísticos e a API multiusuário não expõe IDs sequenciais adivinháveis. O custo é ter IDs longos, que a TUI esconde ao navegar por listas.
