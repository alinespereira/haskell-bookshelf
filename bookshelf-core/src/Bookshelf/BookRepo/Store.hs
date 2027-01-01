-- | Os livros de todos os usuários em um 'Map', com as operações puras que os
-- repositórios em memória e em JSON têm em comum.
module Bookshelf.BookRepo.Store
  ( Store
  , storeDeleteBook
  , storeFindBook
  , storeListBooks
  , storeQueryBooks
  , storeSaveBook
  , storeToBooks
  , storeFromBooks
  )
where

import Bookshelf.Book (Book (bookId, bookOwner))
import Bookshelf.BookQuery (BookQuery)
import Bookshelf.Id (BookId, UserId)
import Data.Map (Map)
import Data.Map qualified as Map

-- | Os livros de cada usuário, por id.
type Store = Map UserId (Map BookId Book)

-- | O livro do usuário com este id, ou 'Nothing' se ele não tem esse livro.
storeFindBook :: BookId -> UserId -> Store -> Maybe Book
storeFindBook bookId userId store =
  Map.lookup bookId =<< Map.lookup userId store

-- | Todos os livros do usuário, em ordem de id.
storeListBooks :: UserId -> Store -> [Book]
storeListBooks userId store = maybe [] Map.elems $ Map.lookup userId store

-- | Os livros do usuário que passam pela consulta, na ordem que ela pede.
storeQueryBooks :: BookQuery -> UserId -> Store -> [Book]
-- TODO: implementar (depende de applyQuery).
storeQueryBooks = undefined

-- | Põe o livro no acervo do usuário, no lugar do que tiver o mesmo id. Usa o
-- usuário recebido, sem conferir o 'bookOwner'.
storeSaveBook :: Book -> UserId -> Store -> Store
storeSaveBook book userId store =
  case Map.lookup userId store of
    Nothing -> Map.insert userId (Map.singleton (bookId book) book) store
    Just userStore -> Map.insert userId (Map.insert (bookId book) book userStore) store

-- | Tira o livro do acervo do usuário. Não faz nada se o id não existe.
storeDeleteBook :: BookId -> UserId -> Store -> Store
storeDeleteBook bookId = Map.adjust (Map.delete bookId)

-- | Agrupa os livros pelo 'bookOwner'. Se um dono tem ids repetidos, fica o
-- último livro da lista.
storeFromBooks :: [Book] -> Store
storeFromBooks = foldl (\store book -> storeSaveBook book (bookOwner book) store) Map.empty

-- | Os livros de todos os usuários.
storeToBooks :: Store -> [Book]
storeToBooks = concatMap Map.elems . Map.elems
