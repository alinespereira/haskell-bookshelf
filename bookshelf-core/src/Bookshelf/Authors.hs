module Bookshelf.Authors
  ( Authors
  , AuthorsError (..)
  , mkAuthors
  , authorsToNonEmpty
  )
where

import Bookshelf.Author (Author)
import Data.List.NonEmpty (NonEmpty)

-- | Os autores de um livro: pelo menos um, na ordem informada.
newtype Authors = Authors (NonEmpty Author)
  deriving stock (Show, Eq)

data AuthorsError
  = NoAuthors
  deriving stock (Show, Eq, Ord)

mkAuthors :: [Author] -> Either AuthorsError Authors
mkAuthors = undefined

authorsToNonEmpty :: Authors -> NonEmpty Author
authorsToNonEmpty = undefined
