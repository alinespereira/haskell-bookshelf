module Bookshelf.Title
  ( Title,
    TitleError (..),
    mkTitle,
    titleToText,
  )
where

import Data.Function (on)
import Data.Text qualified as T

newtype Title = Title T.Text
  deriving stock (Show)

instance Eq Title where
  t1 == t2 = compare t1 t2 == EQ

instance Ord Title where
  compare = compare `on` (T.toCaseFold . titleToText)

newtype TitleError
  = EmptyTitle T.Text
  deriving stock (Eq, Show, Ord)

mkTitle :: T.Text -> Either TitleError Title
mkTitle t =
  let t' = collapseSpaces . T.strip $ t
   in if T.null t'
        then Left $ EmptyTitle t
        else Right $ Title t'

collapseSpaces :: T.Text -> T.Text
collapseSpaces = T.unwords . T.words

titleToText :: Title -> T.Text
titleToText (Title t) = t
