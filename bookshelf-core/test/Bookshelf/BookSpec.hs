module Bookshelf.BookSpec (spec) where

import Bookshelf.Book
import Bookshelf.Generators
import Bookshelf.ReadingStatus
import Data.Set qualified as Set
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec =
  describe "newBookData" $
    prop "começa como quero ler, com os campos opcionais vazios" $
      forAll genTitle $ \title ->
        forAll genAuthors $ \authors ->
          newBookData title authors
            `shouldBe` BookData
              { bookTitle = title
              , bookAuthors = authors
              , bookIsbn = Nothing
              , bookYear = Nothing
              , bookTags = Set.empty
              , bookReadingStatus = WantToRead
              , bookRating = Nothing
              , bookNotes = Nothing
              }
