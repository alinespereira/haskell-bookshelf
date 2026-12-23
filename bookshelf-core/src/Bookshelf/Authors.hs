module Bookshelf.Authors
  ( Authors
  , AuthorsError (..)
  , mkAuthors
  , authorsToNonEmpty
  )
where

import Bookshelf.Author (Author)
import Data.List.NonEmpty (NonEmpty, fromList)

-- | Os autores de um livro: pelo menos um, na ordem informada.
newtype Authors = Authors (NonEmpty Author)
  deriving stock (Show, Eq)

data AuthorsError
  = NoAuthors
  deriving stock (Show, Eq, Ord)

mkAuthors :: [Author] -> Either AuthorsError Authors
mkAuthors authors =
  case authors of
    [] -> Left NoAuthors
    _ -> Right . Authors . fromList . reverse . foldl f [] $ authors
  where
    f acc author = if author `notElem` acc then author : acc else acc

authorsToNonEmpty :: Authors -> NonEmpty Author
authorsToNonEmpty (Authors as) = as
