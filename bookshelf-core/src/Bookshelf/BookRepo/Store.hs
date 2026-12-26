module Bookshelf.BookRepo.Store
  ( Store
  , storeDeleteBook
  , storeFindBook
  , storeListBooks
  , storeSaveBook
  , storeToBooks
  , storeFromBooks
  )
where

import Bookshelf.Book (Book (bookId, bookOwner))
import Bookshelf.Id (BookId, UserId)
import Data.Map (Map)
import Data.Map qualified as Map

type Store = Map UserId (Map BookId Book)

storeFindBook :: BookId -> UserId -> Store -> Maybe Book
storeFindBook bookId userId store =
  Map.lookup bookId =<< Map.lookup userId store

storeListBooks :: UserId -> Store -> [Book]
storeListBooks userId store = maybe [] Map.elems $ Map.lookup userId store

storeSaveBook :: Book -> UserId -> Store -> Store
storeSaveBook book userId store =
  case Map.lookup userId store of
    Nothing -> Map.insert userId (Map.singleton (bookId book) book) store
    Just userStore -> Map.insert userId (Map.insert (bookId book) book userStore) store

storeDeleteBook :: BookId -> UserId -> Store -> Store
storeDeleteBook bookId = Map.adjust (Map.delete bookId)

storeFromBooks :: [Book] -> Store
storeFromBooks = foldl (\store book -> storeSaveBook book (bookOwner book) store) Map.empty

storeToBooks :: Store -> [Book]
storeToBooks = concatMap Map.elems . Map.elems
