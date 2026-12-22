module Bookshelf.Author
  ( Author,
    AuthorError (..),
    mkAuthor,
    authorToText,
  )
where

import Data.Text qualified as T

newtype Author = Author T.Text
  deriving stock (Show)

instance Eq Author where
  (==) = undefined

instance Ord Author where
  compare = undefined

newtype AuthorError
  = EmptyAuthor T.Text
  deriving stock (Eq, Show, Ord)

mkAuthor :: T.Text -> Either AuthorError Author
mkAuthor = undefined

authorToText :: Author -> T.Text
authorToText = undefined
