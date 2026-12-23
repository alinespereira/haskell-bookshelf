module Bookshelf.Authors
  ( Authors
  , AuthorsError (..)
  , mkAuthors
  , authorsToNonEmpty
  )
where

import Bookshelf.Author (Author)
import Data.List.NonEmpty (NonEmpty)
import Data.List.NonEmpty qualified as NE

-- | Os autores de um livro: pelo menos um, na ordem informada.
newtype Authors = Authors (NonEmpty Author)
  deriving stock (Show, Eq)

data AuthorsError
  = NoAuthors
  deriving stock (Show, Eq, Ord)

mkAuthors :: [Author] -> Either AuthorsError Authors
mkAuthors = maybe (Left NoAuthors) (Right . Authors . NE.nub) . NE.nonEmpty

authorsToNonEmpty :: Authors -> NonEmpty Author
authorsToNonEmpty (Authors as) = as
