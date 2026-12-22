module Bookshelf.Tag
  ( Tag,
    TagError (..),
    mkTag,
    tagToText,
  )
where

import Bookshelf.Text (hyphenate, normalizeNonEmpty)
import Data.Text qualified as T

newtype Tag = Tag T.Text
  deriving stock (Show, Eq, Ord)

newtype TagError
  = EmptyTag T.Text
  deriving stock (Eq, Show, Ord)

mkTag :: T.Text -> Either TagError Tag
mkTag = fmap Tag . normalizeNonEmpty EmptyTag hyphenate

tagToText :: Tag -> T.Text
tagToText (Tag t) = t
