-- | Lista de autores de um livro.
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

-- | Os autores de um livro: pelo menos um, na ordem informada e sem repetição.
-- Só 'mkAuthors' cria um t'Authors'.
newtype Authors = Authors (NonEmpty Author)
  deriving stock (Show, Eq)

-- | Por que uma lista não serve como autores de um livro.
data AuthorsError
  = -- | A lista está vazia.
    NoAuthors
  deriving stock (Show, Eq, Ord)

-- | Valida a lista de autores. Um autor repetido fica só na primeira vez, com a
-- grafia dela.
mkAuthors :: [Author] -> Either AuthorsError Authors
mkAuthors = maybe (Left NoAuthors) (Right . Authors . NE.nub) . NE.nonEmpty

-- | Os autores, na ordem informada.
authorsToNonEmpty :: Authors -> NonEmpty Author
authorsToNonEmpty (Authors as) = as
