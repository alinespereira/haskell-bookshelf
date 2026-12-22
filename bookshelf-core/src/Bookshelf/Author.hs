module Bookshelf.Author
  ( Author,
    AuthorError (..),
    mkAuthor,
    authorToText,
  )
where

import Bookshelf.Text (collapseSpaces, compareIgnoringCase, normalizeNonEmpty)
import Data.Function (on)
import Data.Text qualified as T

newtype Author = Author T.Text
  deriving stock (Show)

instance Eq Author where
  a1 == a2 = compare a1 a2 == EQ

instance Ord Author where
  compare = compareIgnoringCase `on` authorToText

newtype AuthorError
  = EmptyAuthor T.Text
  deriving stock (Eq, Show, Ord)

mkAuthor :: T.Text -> Either AuthorError Author
mkAuthor = fmap Author . normalizeNonEmpty EmptyAuthor collapseSpaces

authorToText :: Author -> T.Text
authorToText (Author t) = t
