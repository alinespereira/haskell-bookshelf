-- | Repositório de livros em memória, para os testes.
module Bookshelf.BookRepo.Memory
  ( newMemoryBookRepo
  )
where

import Bookshelf.BookRepo (BookRepo)
import Bookshelf.Id (UserId)

-- | Cria um armazenamento vazio e devolve o repositório de cada usuário.
--
-- Todos os repositórios obtidos da mesma função devolvida usam o mesmo
-- armazenamento. Cada chamada de 'newMemoryBookRepo' cria outro, independente.
newMemoryBookRepo :: IO (UserId -> BookRepo IO)
newMemoryBookRepo = undefined
