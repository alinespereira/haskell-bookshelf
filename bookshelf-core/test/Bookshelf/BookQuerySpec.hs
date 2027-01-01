module Bookshelf.BookQuerySpec (spec) where

import Bookshelf.Author
import Bookshelf.Authors
import Bookshelf.Book
import Bookshelf.BookQuery
import Bookshelf.Generators
import Bookshelf.Id
import Bookshelf.Rating
import Bookshelf.ReadingStatus
import Bookshelf.Tag
import Bookshelf.Title
import Data.Foldable (for_)
import Data.List (sortOn)
import Data.Set qualified as S
import Data.Text qualified as T
import Data.Time (Day (ModifiedJulianDay), UTCTime (UTCTime))
import Data.UUID.Types qualified as UUID
import Data.Word (Word32)
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  describe "matchesQuery" $ do
    prop "sem busca nem filtros, aceita qualquer livro" $
      forAll genBookData $ \book ->
        matchesQuery allBooks book

    let book =
          (bookData (bookBy 1 "Duna" ["Frank Herbert"]))
            { bookReadingStatus = Reading
            , bookTags = tags ["ficção", "deserto"]
            }

    for_
      [ ("o texto", allBooks {queryText = "herbert"})
      , ("o status", allBooks {queryStatuses = S.fromList [Reading]})
      , ("um dos status", allBooks {queryStatuses = S.fromList [WantToRead, Reading]})
      , ("uma das tags do livro", allBooks {queryTags = tags ["ficção"]})
      , ("todas as tags do livro", allBooks {queryTags = tags ["deserto", "ficção"]})
      ,
        ( "o texto, o status e a tag"
        , allBooks
            { queryText = "duna"
            , queryStatuses = S.fromList [Reading]
            , queryTags = tags ["ficção"]
            }
        )
      ]
      $ \(description, query) ->
        it ("aceita com " <> description) $
          book `shouldSatisfy` matchesQuery query

    -- Nos três primeiros, os outros dois critérios aceitam o livro.
    for_
      [
        ( "outro texto"
        , allBooks
            { queryText = "messias"
            , queryStatuses = S.fromList [Reading]
            , queryTags = tags ["ficção"]
            }
        )
      ,
        ( "outros status"
        , allBooks
            { queryText = "duna"
            , queryStatuses = S.fromList [WantToRead, Finished]
            , queryTags = tags ["ficção"]
            }
        )
      ,
        ( "outra tag"
        , allBooks
            { queryText = "duna"
            , queryStatuses = S.fromList [Reading]
            , queryTags = tags ["trabalho"]
            }
        )
      , ("uma tag que ele tem e outra que não", allBooks {queryTags = tags ["ficção", "trabalho"]})
      ]
      $ \(description, query) ->
        it ("recusa com " <> description) $
          book `shouldNotSatisfy` matchesQuery query

  describe "compareBooks" $ do
    it "ordena pelo título, sem diferenciar maiúsculas nem acentos" $ do
      let books = [bookBy 1 "Fundação" ["B"], bookBy 2 "Édipo Rei" ["C"], bookBy 3 "duna" ["A"]]
      sortedIds SortByTitle Ascending books `shouldBe` ids [3, 2, 1]
      sortedIds SortByTitle Descending books `shouldBe` ids [1, 2, 3]

    it "ordena pelo primeiro autor, sem diferenciar maiúsculas nem acentos" $ do
      let books =
            [ bookBy 1 "A" ["Fernando Pessoa"]
            , bookBy 2 "B" ["Érico Veríssimo", "Ana Souza"]
            , bookBy 3 "C" ["clarice Lispector"]
            ]
      sortedIds SortByAuthor Ascending books `shouldBe` ids [3, 2, 1]
      sortedIds SortByAuthor Descending books `shouldBe` ids [1, 2, 3]

    it "ordena pela nota, com os livros sem nota no fim nos dois sentidos" $ do
      let books =
            [ bookBy 1 "A" ["X"]
            , rated maxRating (bookBy 2 "B" ["X"])
            , rated minRating (bookBy 3 "C" ["X"])
            ]
      sortedIds SortByRating Ascending books `shouldBe` ids [3, 2, 1]
      sortedIds SortByRating Descending books `shouldBe` ids [2, 3, 1]

    it "ordena pela data de cadastro" $ do
      let books = [createdOn 60002 (bookBy 1 "A" ["X"]), createdOn 60001 (bookBy 2 "B" ["X"])]
      sortedIds SortByCreatedAt Ascending books `shouldBe` ids [2, 1]
      sortedIds SortByCreatedAt Descending books `shouldBe` ids [1, 2]

    for_ [minBound .. maxBound] $ \direction -> do
      for_ [SortByAuthor, SortByRating, SortByCreatedAt] $ \field ->
        it ("desempata pelo título de A a Z, com " <> show field <> " " <> show direction) $
          sortedIds field direction [bookBy 1 "Duna" ["X"], bookBy 2 "Água Viva" ["X"]]
            `shouldBe` ids [2, 1]

      for_ [minBound .. maxBound] $ \field ->
        it ("com o mesmo título, desempata pelo id, com " <> show field <> " " <> show direction) $
          sortedIds field direction [bookBy 2 "Édipo" ["X"], bookBy 1 "edipo" ["X"]]
            `shouldBe` ids [1, 2]

  describe "applyQuery" $ do
    prop "devolve exatamente os livros que passam pela consulta" $
      forAll (genBooks =<< genUserId) $ \books ->
        forAll (genBookQuery books) $ \query ->
          map show (sortOn bookId (applyQuery query books))
            `shouldBe` map show (sortOn bookId (filter (matchesQuery query . bookData) books))

    prop "devolve os livros na ordem pedida" $
      forAll (genBooks =<< genUserId) $ \books ->
        forAll (genBookQuery books) $ \query -> do
          let found = applyQuery query books
          zipWith (compareBooks (queryOrder query)) found (drop 1 found)
            `shouldSatisfy` all (== LT)

-- | Os ids dos livros, depois de ordenados por uma consulta sem filtros.
sortedIds :: SortField -> SortDirection -> [Book] -> [BookId]
sortedIds field direction =
  map bookId . applyQuery allBooks {queryOrder = BookOrder field direction}

-- | Um livro só com o id, o título e os autores. Os outros campos são iguais em
-- todos.
bookBy :: Word32 -> T.Text -> [T.Text] -> Book
bookBy n title authors =
  Book
    { bookId = idFrom n
    , bookOwner = UserId UUID.nil
    , bookCreatedAt = UTCTime (ModifiedJulianDay 60000) 0
    , bookData =
        newBookData
          (valid (mkTitle title))
          (valid (mkAuthors (map (valid . mkAuthor) authors)))
    }

rated :: Int -> Book -> Book
rated rating book = book {bookData = (bookData book) {bookRating = Just (valid (mkRating rating))}}

createdOn :: Integer -> Book -> Book
createdOn day book = book {bookCreatedAt = UTCTime (ModifiedJulianDay day) 0}

tags :: [T.Text] -> S.Set Tag
tags = S.fromList . map (valid . mkTag)

ids :: [Word32] -> [BookId]
ids = map idFrom

idFrom :: Word32 -> BookId
idFrom n = BookId (UUID.fromWords 0 0 0 n)
