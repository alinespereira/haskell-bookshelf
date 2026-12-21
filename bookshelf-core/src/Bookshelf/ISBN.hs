module Bookshelf.ISBN
  ( ISBN,
    mkIsbn,
  )
where

import Data.Function (on)
import Data.Text qualified as T

data ISBN
  = ISBN10 T.Text
  | ISBN13 T.Text
  deriving stock (Show)

instance Eq ISBN where
  (==) = (==) `on` toIsbn13Text

toIsbn13Text :: ISBN -> T.Text
toIsbn13Text (ISBN13 s) = s
toIsbn13Text (ISBN10 s) = T.pack "978" <> s

data ISBNError
  = InvalidISBNString T.Text
  | InvalidISBNLength (T.Text, Int)
  deriving stock (Show, Eq)

removableChars :: [Char]
removableChars = " -"

mkIsbn :: T.Text -> Either ISBNError ISBN
mkIsbn s =
  let s' = T.filter (`notElem` removableChars) s
   in case T.length s' of
        10 -> Right . ISBN10 $ s'
        13 -> Right . ISBN13 $ s'
        n -> Left $ InvalidISBNLength (s', n)

validate :: T.Text -> Either ISBNError T.Text
validate s =
  case T.length s of
    10 -> _
    13 -> _
    n -> Left $ InvalidISBNLength (s, n)
