-- | Nome de um autor, validado e normalizado.
module Bookshelf.Author
  ( Author
  , AuthorError (..)
  , mkAuthor
  , authorToText
  )
where

import Bookshelf.Text (collapseSpaces, compareIgnoringCase, normalizeNonEmpty)
import Data.Function (on)
import Data.Text qualified as T

-- | Um nome não vazio, sem espaços nas pontas e com os internos reduzidos a um.
--
-- A comparação ignora maiúsculas, mas diferencia acentos. Só 'mkAuthor' cria um
-- t'Author'.
newtype Author = Author T.Text
  deriving stock (Show)

instance Eq Author where
  a1 == a2 = compare a1 a2 == EQ

instance Ord Author where
  compare = compareIgnoringCase `on` authorToText

-- | Por que um texto não é um autor.
newtype AuthorError
  = -- | O nome é vazio ou só tem espaços. Leva o texto original.
    EmptyAuthor T.Text
  deriving stock (Eq, Show, Ord)

-- | Valida e normaliza o nome de um autor.
mkAuthor :: T.Text -> Either AuthorError Author
mkAuthor = fmap Author . normalizeNonEmpty EmptyAuthor collapseSpaces

-- | O nome normalizado, com as maiúsculas como foram informadas.
authorToText :: Author -> T.Text
authorToText (Author t) = t
