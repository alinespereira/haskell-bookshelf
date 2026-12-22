module Bookshelf.Title
  ( Title,
    TitleError (..),
    mkTitle,
    titleToText,
  )
where

import Bookshelf.Text (collapseSpaces, compareIgnoringCase, normalizeNonEmpty)
import Data.Function (on)
import Data.Text qualified as T

newtype Title = Title T.Text
  deriving stock (Show)

instance Eq Title where
  t1 == t2 = compare t1 t2 == EQ

instance Ord Title where
  compare = compareIgnoringCase `on` titleToText

newtype TitleError
  = EmptyTitle T.Text
  deriving stock (Eq, Show, Ord)

mkTitle :: T.Text -> Either TitleError Title
mkTitle = fmap Title . normalizeNonEmpty EmptyTitle collapseSpaces

titleToText :: Title -> T.Text
titleToText (Title t) = t
