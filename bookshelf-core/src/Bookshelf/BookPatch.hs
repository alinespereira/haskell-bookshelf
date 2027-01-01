-- | Edição parcial dos dados de um livro.
module Bookshelf.BookPatch
  ( BookPatch (..)
  , Change (..)
  , emptyPatch
  , applyPatch
  )
where

import Bookshelf.Authors (Authors)
import Bookshelf.Book
import Bookshelf.ISBN (ISBN)
import Bookshelf.Rating (Rating)
import Bookshelf.ReadingStatus (ReadingStatus)
import Bookshelf.Tag (Tag)
import Bookshelf.Title (Title)
import Data.Set (Set)
import Data.Text qualified as T

-- | O que fazer com um campo.
--
-- Nos campos opcionais, 'Keep' não muda o valor e @'Replace' 'Nothing'@ limpa.
data Change a
  = Keep
  | Replace a
  deriving stock (Show, Eq)

-- | Uma mudança para cada campo de 'BookData'.
data BookPatch = BookPatch
  { patchTitle :: Change Title
  , patchAuthors :: Change Authors
  , patchIsbn :: Change (Maybe ISBN)
  , patchYear :: Change (Maybe Int)
  , patchTags :: Change (Set Tag)
  -- ^ Troca o conjunto inteiro de tags.
  , patchReadingStatus :: Change ReadingStatus
  , patchRating :: Change (Maybe Rating)
  , patchNotes :: Change (Maybe T.Text)
  }
  deriving stock (Show, Eq)

-- | Não muda nada. Para editar só alguns campos, parta dela:
--
-- > emptyPatch {patchYear = Replace (Just 1965), patchNotes = Replace Nothing}
emptyPatch :: BookPatch
emptyPatch =
  BookPatch
    { patchTitle = Keep
    , patchAuthors = Keep
    , patchIsbn = Keep
    , patchYear = Keep
    , patchTags = Keep
    , patchReadingStatus = Keep
    , patchRating = Keep
    , patchNotes = Keep
    }

-- | Os dados do livro depois da edição.
applyPatch :: BookPatch -> BookData -> BookData
applyPatch patch book =
  book
    { bookTitle = apply (patchTitle patch) (bookTitle book)
    , bookAuthors = apply (patchAuthors patch) (bookAuthors book)
    , bookIsbn = apply (patchIsbn patch) (bookIsbn book)
    , bookYear = apply (patchYear patch) (bookYear book)
    , bookTags = apply (patchTags patch) (bookTags book)
    , bookReadingStatus = apply (patchReadingStatus patch) (bookReadingStatus book)
    , bookRating = apply (patchRating patch) (bookRating book)
    , bookNotes = apply (patchNotes patch) (bookNotes book)
    }

apply :: Change a -> a -> a
apply Keep old = old
apply (Replace new) _ = new
