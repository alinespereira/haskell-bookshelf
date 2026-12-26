-- | Título de um livro, validado e normalizado.
module Bookshelf.Title
  ( Title
  , TitleError (..)
  , mkTitle
  , titleToText
  )
where

import Bookshelf.Text (collapseSpaces, compareIgnoringCase, normalizeNonEmpty)
import Data.Function (on)
import Data.Text qualified as T

-- | Um título não vazio, sem espaços nas pontas e com os internos reduzidos a
-- um.
--
-- A comparação ignora maiúsculas, mas diferencia acentos. Só 'mkTitle' cria um
-- t'Title'.
newtype Title = Title T.Text
  deriving stock (Show)

instance Eq Title where
  t1 == t2 = compare t1 t2 == EQ

instance Ord Title where
  compare = compareIgnoringCase `on` titleToText

-- | Por que um texto não é um título.
newtype TitleError
  = -- | O título é vazio ou só tem espaços. Leva o texto original.
    EmptyTitle T.Text
  deriving stock (Eq, Show, Ord)

-- | Valida e normaliza um título.
mkTitle :: T.Text -> Either TitleError Title
mkTitle = fmap Title . normalizeNonEmpty EmptyTitle collapseSpaces

-- | O título normalizado, com as maiúsculas como foram informadas.
titleToText :: Title -> T.Text
titleToText (Title t) = t
