module Bookshelf.ReadingStatus
  ( ReadingStatus (..),
  )
where

data ReadingStatus
  = WantToRead
  | Reading
  | Finished
  | Abandoned
  deriving stock (Show, Eq, Ord, Enum, Bounded)
