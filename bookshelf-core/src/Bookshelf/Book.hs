-- | O livro do acervo e os seus dados.
module Bookshelf.Book
  ( Book (..)
  , BookData (..)
  , newBookData
  )
where

import Bookshelf.Authors (Authors)
import Bookshelf.ISBN (ISBN)
import Bookshelf.Id (BookId, UserId)
import Bookshelf.Rating (Rating)
import Bookshelf.ReadingStatus (ReadingStatus (WantToRead))
import Bookshelf.Tag (Tag)
import Bookshelf.Title (Title)
import Data.Set (Set)
import Data.Set qualified as S
import Data.Text qualified as T
import Data.Time (UTCTime)

-- | Um livro do acervo: o que o core define ao criar, mais os dados que o
-- usuário informa.
data Book = Book
  { bookId :: BookId
  , bookOwner :: UserId
  , bookCreatedAt :: UTCTime
  , bookData :: BookData
  }
  deriving stock (Show, Eq)

-- | Os dados que o usuário informa e pode editar.
data BookData = BookData
  { bookTitle :: Title
  , bookAuthors :: Authors
  , bookIsbn :: Maybe ISBN
  , bookYear :: Maybe Int
  , bookTags :: Set Tag
  , bookReadingStatus :: ReadingStatus
  , bookRating :: Maybe Rating
  , bookNotes :: Maybe T.Text
  }
  deriving stock (Show, Eq)

-- | Os dados de um livro só com os campos obrigatórios. Os outros ficam com
-- os valores padrão do docs/PLAN.md.
newBookData :: Title -> Authors -> BookData
newBookData title authors =
  BookData
    { bookTitle = title
    , bookAuthors = authors
    , bookIsbn = Nothing
    , bookYear = Nothing
    , bookTags = S.empty
    , bookReadingStatus = WantToRead
    , bookRating = Nothing
    , bookNotes = Nothing
    }
