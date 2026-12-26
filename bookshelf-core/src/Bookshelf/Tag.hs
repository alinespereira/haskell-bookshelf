-- | Tag de um livro, validada e normalizada.
module Bookshelf.Tag
  ( Tag
  , TagError (..)
  , mkTag
  , tagToText
  )
where

import Bookshelf.Text (normalizeNonEmpty, toSlug)
import Data.Text qualified as T

-- | Uma etiqueta não vazia, em minúsculas e com hifens no lugar dos espaços,
-- como @ficção-científica@. Só 'mkTag' cria uma t'Tag'.
newtype Tag = Tag T.Text
  deriving stock (Show, Eq, Ord)

-- | Por que um texto não é uma tag.
newtype TagError
  = -- | O texto é vazio ou só tem espaços e hifens. Leva o texto original.
    EmptyTag T.Text
  deriving stock (Eq, Show, Ord)

-- | Valida uma tag e a normaliza com 'toSlug'.
mkTag :: T.Text -> Either TagError Tag
mkTag = fmap Tag . normalizeNonEmpty EmptyTag toSlug

-- | A tag normalizada.
tagToText :: Tag -> T.Text
tagToText (Tag t) = t
