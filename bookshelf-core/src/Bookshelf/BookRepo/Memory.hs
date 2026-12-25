-- | Repositório de livros em memória, para os testes.
module Bookshelf.BookRepo.Memory
  ( newMemoryBookRepo
  )
where

import Bookshelf.Book (Book, bookId)
import Bookshelf.BookRepo
import Bookshelf.Id (BookId, UserId)
import Data.IORef (IORef, modifyIORef', newIORef, readIORef)
import Data.Map (Map)
import Data.Map qualified as Map

type Store = Map UserId (Map BookId Book)

-- | Cria um armazenamento vazio e devolve o repositório de cada usuário.
--
-- Todos os repositórios obtidos da mesma função devolvida usam o mesmo
-- armazenamento. Cada chamada de 'newMemoryBookRepo' cria outro, independente.
newMemoryBookRepo :: IO (UserId -> BookRepo IO)
newMemoryBookRepo = do
  store <- newIORef Map.empty
  pure (memoryBookRepo store)

memoryBookRepo :: IORef Store -> UserId -> BookRepo IO
memoryBookRepo store userId =
  BookRepo
    { findBook = \bookId -> memoryFindBook bookId userId <$> readIORef store
    , listBooks = memoryListBooks userId <$> readIORef store
    , saveBook = \book -> modifyIORef' store (memorySaveBook book userId)
    , deleteBook = \bookId -> modifyIORef' store (memoryDeleteBook bookId userId)
    }

memoryFindBook :: BookId -> UserId -> Store -> Maybe Book
memoryFindBook bookId userId store =
  Map.lookup bookId =<< Map.lookup userId store

memoryListBooks :: UserId -> Store -> [Book]
memoryListBooks userId store = maybe [] Map.elems $ Map.lookup userId store

memorySaveBook :: Book -> UserId -> Store -> Store
memorySaveBook book userId store =
  case Map.lookup userId store of
    Nothing -> Map.insert userId (Map.singleton (bookId book) book) store
    Just userStore -> Map.insert userId (Map.insert (bookId book) book userStore) store

memoryDeleteBook :: BookId -> UserId -> Store -> Store
memoryDeleteBook bookId userId store =
  case Map.lookup userId store of
    Nothing -> store
    Just userStore -> Map.insert userId (Map.filterKeys (/= bookId) userStore) store
