-- | O formato do arquivo JSON que guarda os livros, sem ler nem gravar nada.
--
-- Um arquivo com um livro:
--
-- > { "version": 1
-- > , "books":
-- >     [ { "id": "7d9f3c52-6c0e-4b0a-9a55-0f2d5b1c8e11"
-- >       , "owner": "c1a7e0de-32f4-4f0c-8f6b-2f9f8a4f7b22"
-- >       , "createdAt": "2026-12-25T22:49:47Z"
-- >       , "title": "Duna"
-- >       , "authors": ["Frank Herbert"]
-- >       , "isbn": "9780441172719"
-- >       , "year": 1965
-- >       , "tags": ["ficção"]
-- >       , "readingStatus": "wantToRead"
-- >       , "rating": 5
-- >       , "notes": "Emprestar para a Ana."
-- >       }
-- >     ]
-- > }
--
-- Os campos opcionais vazios (@isbn@, @year@, @rating@ e @notes@) são gravados
-- como @null@. Os valores de @readingStatus@ são @wantToRead@, @reading@,
-- @finished@ e @abandoned@.
module Bookshelf.BookRepo.JSON.Format
  ( encodeBooks
  , decodeBooks
  )
where

import Bookshelf.Author (authorToText, mkAuthor)
import Bookshelf.Authors (authorsToNonEmpty, mkAuthors)
import Bookshelf.Book (Book (..), BookData (..))
import Bookshelf.ISBN (isbnToText, mkIsbn)
import Bookshelf.Id (BookId (..), UserId (..))
import Bookshelf.Rating (mkRating, ratingToInt)
import Bookshelf.ReadingStatus (ReadingStatus (..))
import Bookshelf.Tag (mkTag, tagToText)
import Bookshelf.Title (mkTitle, titleToText)
import Data.Aeson
import Data.Bifunctor (first)
import Data.ByteString (ByteString, toStrict)
import Data.Char (toLower)
import Data.List.NonEmpty qualified as NE
import Data.Map qualified as Map
import Data.Set qualified as S
import Data.Text qualified as T
import Data.Time (UTCTime)
import Data.UUID.Types (UUID)
import GHC.Generics (Generic)

-- | O arquivo inteiro.
data BooksFile = BooksFile
  { fileVersion :: Int
  , fileBooks :: [BookJson]
  }
  deriving stock (Generic)

instance FromJSON BooksFile where
  parseJSON = genericParseJSON (withoutPrefix "file")

instance ToJSON BooksFile where
  toJSON = genericToJSON (withoutPrefix "file")
  toEncoding = genericToEncoding (withoutPrefix "file")

-- | Um livro como está no arquivo, ainda sem validação.
data BookJson = BookJson
  { jsonId :: UUID
  , jsonOwner :: UUID
  , jsonCreatedAt :: UTCTime
  , jsonTitle :: T.Text
  , jsonAuthors :: [T.Text]
  , jsonIsbn :: Maybe T.Text
  , jsonYear :: Maybe Int
  , jsonTags :: [T.Text]
  , jsonReadingStatus :: T.Text
  , jsonRating :: Maybe Int
  , jsonNotes :: Maybe T.Text
  }
  deriving stock (Generic)

instance FromJSON BookJson where
  parseJSON = genericParseJSON (withoutPrefix "json")

instance ToJSON BookJson where
  toJSON = genericToJSON (withoutPrefix "json")
  toEncoding = genericToEncoding (withoutPrefix "json")

-- | Tira o prefixo dos campos: com @"json"@, @jsonCreatedAt@ vira @createdAt@.
withoutPrefix :: String -> Options
withoutPrefix prefix =
  defaultOptions {fieldLabelModifier = lowerFirst . drop (length prefix)}
  where
    lowerFirst (c : cs) = toLower c : cs
    lowerFirst [] = []

-- | A versão do formato que este módulo grava, e a única que ele lê.
currentVersion :: Int
currentVersion = 1

-- | O conteúdo do arquivo com estes livros, de todos os usuários.
encodeBooks :: [Book] -> ByteString
encodeBooks books =
  toStrict (encode (BooksFile currentVersion (map toBookJson books)))

-- | Os livros de um arquivo, ou uma mensagem que diz por que ele é inválido.
--
-- Cada campo passa pelo seu smart constructor, então um arquivo editado à mão
-- não cria um livro inválido. Uma versão diferente de 1 também é recusada, e
-- um id repetido para o mesmo dono também: só um dos livros seria mantido.
decodeBooks :: ByteString -> Either String [Book]
decodeBooks content = do
  file <- eitherDecodeStrict content
  if fileVersion file == currentVersion
    then rejectRepeatedIds =<< traverse fromBookJson (fileBooks file)
    else Left ("versão desconhecida: " <> show (fileVersion file))

-- | Recusa a lista se algum dono tem dois livros com o mesmo id.
rejectRepeatedIds :: [Book] -> Either String [Book]
rejectRepeatedIds books =
  case Map.keys (Map.filter (> 1) counts) of
    [] -> Right books
    repeated -> Left ("ids repetidos: " <> show [bid | (_, BookId bid) <- repeated])
  where
    counts = Map.fromListWith (+) [((bookOwner b, bookId b), 1 :: Int) | b <- books]

toBookJson :: Book -> BookJson
toBookJson (Book (BookId bid) (UserId owner) createdAt book) =
  BookJson
    { jsonId = bid
    , jsonOwner = owner
    , jsonCreatedAt = createdAt
    , jsonTitle = titleToText (bookTitle book)
    , jsonAuthors = authorToText <$> NE.toList (authorsToNonEmpty (bookAuthors book))
    , jsonIsbn = isbnToText <$> bookIsbn book
    , jsonYear = bookYear book
    , jsonTags = tagToText <$> S.toList (bookTags book)
    , jsonReadingStatus = statusToText (bookReadingStatus book)
    , jsonRating = ratingToInt <$> bookRating book
    , jsonNotes = bookNotes book
    }

-- | Valida cada campo. Para no primeiro erro.
fromBookJson :: BookJson -> Either String Book
fromBookJson book = do
  title <- first show (mkTitle (jsonTitle book))
  authorList <- first show (traverse mkAuthor (jsonAuthors book))
  authors <- first show (mkAuthors authorList)
  isbn <- first show (traverse mkIsbn (jsonIsbn book))
  tags <- first show (traverse mkTag (jsonTags book))
  status <- statusFromText (jsonReadingStatus book)
  rating <- first show (traverse mkRating (jsonRating book))
  pure
    Book
      { bookId = BookId (jsonId book)
      , bookOwner = UserId (jsonOwner book)
      , bookCreatedAt = jsonCreatedAt book
      , bookData =
          BookData
            { bookTitle = title
            , bookAuthors = authors
            , bookIsbn = isbn
            , bookYear = jsonYear book
            , bookTags = S.fromList tags
            , bookReadingStatus = status
            , bookRating = rating
            , bookNotes = jsonNotes book
            }
      }

statusToText :: ReadingStatus -> T.Text
statusToText status = case status of
  WantToRead -> "wantToRead"
  Reading -> "reading"
  Finished -> "finished"
  Abandoned -> "abandoned"

statusFromText :: T.Text -> Either String ReadingStatus
statusFromText t =
  maybe (Left ("status inválido: " <> show t)) Right (lookup t table)
  where
    table = [(statusToText s, s) | s <- [minBound .. maxBound]]
