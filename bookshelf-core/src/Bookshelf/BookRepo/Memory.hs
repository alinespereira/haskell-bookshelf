-- | Repositório de livros em memória, para os testes.
module Bookshelf.BookRepo.Memory
  ( newMemoryBookRepo
  )
where

import Bookshelf.BookRepo
import Bookshelf.BookRepo.Store
import Bookshelf.Id (UserId)
import Data.IORef (IORef, modifyIORef', newIORef, readIORef)
import Data.Map qualified as Map

-- | Cria um armazenamento vazio e devolve o repositório de cada usuário.
--
-- Todos os repositórios obtidos da mesma função devolvida usam o mesmo
-- armazenamento. Cada chamada de 'newMemoryBookRepo' cria outro, independente.
newMemoryBookRepo :: IO (UserId -> BookRepo IO)
newMemoryBookRepo = do
  store <- newIORef Map.empty
  pure (memoryBookRepo store)

-- | O repositório de um usuário, sobre o armazenamento de todos.
memoryBookRepo :: IORef Store -> UserId -> BookRepo IO
memoryBookRepo store userId =
  BookRepo
    { findBook = \bookId -> storeFindBook bookId userId <$> readIORef store
    , listBooks = storeListBooks userId <$> readIORef store
    , queryBooks = \query -> storeQueryBooks query userId <$> readIORef store
    , saveBook = \book -> modifyIORef' store (storeSaveBook book userId)
    , deleteBook = \bookId -> modifyIORef' store (storeDeleteBook bookId userId)
    }
