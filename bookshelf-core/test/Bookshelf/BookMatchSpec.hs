module Bookshelf.BookMatchSpec (spec) where

import Bookshelf.Author
import Bookshelf.Authors
import Bookshelf.Book
import Bookshelf.BookMatch
import Bookshelf.Generators
import Bookshelf.ISBN
import Bookshelf.Title
import Data.Foldable (for_)
import Data.Maybe (isJust)
import Data.Text qualified as T
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  describe "matchesText" $ do
    let book = bookBy "Memórias Póstumas de Brás Cubas" ["Machado de Assis", "Ana Souza"]

    for_
      [ ("o título inteiro", "Memórias Póstumas de Brás Cubas")
      , ("um pedaço do título", "tumas de br")
      , ("um pedaço de um autor", "machado")
      , ("um autor que não é o primeiro", "souza")
      , ("um texto sem os acentos", "memorias postumas")
      , ("um texto com acentos a mais", "machádo")
      , ("um texto com espaços extras", "  brás   cubas ")
      , ("um texto vazio", "")
      , ("um texto só com espaços", " \t ")
      ]
      $ \(description, query) ->
        it ("encontra com " <> description) $
          book `shouldSatisfy` matchesText query

    for_
      [ ("um texto que não aparece", "Dom Casmurro")
      , ("um texto dividido entre o título e o autor", "Cubas Machado")
      ]
      $ \(description, query) ->
        it ("não encontra com " <> description) $
          book `shouldNotSatisfy` matchesText query

  describe "isPossibleDuplicate" $ do
    prop "reconhece o mesmo ISBN, mesmo com o resto diferente" $
      forAll genIsbn $ \isbn ->
        forAll genBookData $ \a ->
          forAll genBookData $ \b ->
            isPossibleDuplicate a {bookIsbn = Just isbn} b {bookIsbn = Just isbn}

    prop "reconhece um ISBN-10 e a sua conversão para 13" $
      forAll (genIsbn `suchThat` (isJust . isbnToIsbn10)) $ \isbn13 ->
        let isbn10 = either (const Nothing) Just . mkIsbn =<< isbnToIsbn10 isbn13
         in isPossibleDuplicate
              (bookBy "Duna" ["Frank Herbert"]) {bookIsbn = Just isbn13}
              (bookBy "Dune" ["F. Herbert"]) {bookIsbn = isbn10}

    it "reconhece o mesmo título com um autor em comum, em qualquer posição" $
      bookBy "Belas Maldições" ["Neil Gaiman", "Terry Pratchett"]
        `shouldSatisfy` isPossibleDuplicate (bookBy "Belas Maldições" ["Terry Pratchett"])

    it "ignora maiúsculas, acentos e espaços no título e no autor" $
      bookBy "Ensaio sobre a Lucidez" ["José Saramago"]
        `shouldSatisfy` isPossibleDuplicate (bookBy "ENSAIO  sobre a lucídez" ["jose  saramago"])

    it "com ISBNs diferentes, ainda compara o título e os autores" $ do
      let duna = bookBy "Duna" ["Frank Herbert"]
          withIsbn isbn = duna {bookIsbn = Just (valid (mkIsbn isbn))}
      withIsbn "9780441172719" `shouldSatisfy` isPossibleDuplicate (withIsbn "9780306406157")

    it "não reconhece o mesmo título sem autor em comum" $
      bookBy "Poemas" ["Cecília Meireles"]
        `shouldNotSatisfy` isPossibleDuplicate (bookBy "Poemas" ["Fernando Pessoa"])

    -- Os dois também estão sem ISBN, o que não conta como o mesmo ISBN.
    it "não reconhece títulos diferentes do mesmo autor" $
      bookBy "Duna" ["Frank Herbert"]
        `shouldNotSatisfy` isPossibleDuplicate (bookBy "Messias de Duna" ["Frank Herbert"])

-- | Um livro só com o título e os autores.
bookBy :: T.Text -> [T.Text] -> BookData
bookBy title authors =
  newBookData
    (valid (mkTitle title))
    (valid (mkAuthors (map (valid . mkAuthor) authors)))
