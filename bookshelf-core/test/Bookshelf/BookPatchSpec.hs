module Bookshelf.BookPatchSpec (spec) where

import Bookshelf.Book
import Bookshelf.BookPatch
import Bookshelf.Generators
import Data.Foldable (for_)
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

-- Os testes comparam o 'show', porque o 'Eq' de título e de autor ignora
-- maiúsculas e deixaria passar uma mudança de grafia.
spec :: Spec
spec =
  describe "applyPatch" $ do
    prop "com a edição vazia, não muda nada" $
      forAll genBookData $ \old ->
        show (applyPatch emptyPatch old) === show old

    for_ singleChanges $ \(field, patchFrom, expected) ->
      prop ("muda só " <> field) $
        forAll genBookData $ \old ->
          forAll genBookData $ \new ->
            show (applyPatch (patchFrom new) old) === show (expected new old)

    prop "limpa os campos opcionais" $
      forAll genBookData $ \old -> do
        let clearAll =
              emptyPatch
                { patchIsbn = Replace Nothing
                , patchYear = Replace Nothing
                , patchRating = Replace Nothing
                , patchNotes = Replace Nothing
                }
        show (applyPatch clearAll old)
          === show old {bookIsbn = Nothing, bookYear = Nothing, bookRating = Nothing, bookNotes = Nothing}

-- | Para cada campo: a edição que copia o campo de outros dados e o resultado
-- esperado, dados os outros dados e os originais.
singleChanges :: [(String, BookData -> BookPatch, BookData -> BookData -> BookData)]
singleChanges =
  [
    ( "o título"
    , \new -> emptyPatch {patchTitle = Replace (bookTitle new)}
    , \new old -> old {bookTitle = bookTitle new}
    )
  ,
    ( "os autores"
    , \new -> emptyPatch {patchAuthors = Replace (bookAuthors new)}
    , \new old -> old {bookAuthors = bookAuthors new}
    )
  ,
    ( "o ISBN"
    , \new -> emptyPatch {patchIsbn = Replace (bookIsbn new)}
    , \new old -> old {bookIsbn = bookIsbn new}
    )
  ,
    ( "o ano"
    , \new -> emptyPatch {patchYear = Replace (bookYear new)}
    , \new old -> old {bookYear = bookYear new}
    )
  ,
    ( "as tags"
    , \new -> emptyPatch {patchTags = Replace (bookTags new)}
    , \new old -> old {bookTags = bookTags new}
    )
  ,
    ( "o status de leitura"
    , \new -> emptyPatch {patchReadingStatus = Replace (bookReadingStatus new)}
    , \new old -> old {bookReadingStatus = bookReadingStatus new}
    )
  ,
    ( "a nota"
    , \new -> emptyPatch {patchRating = Replace (bookRating new)}
    , \new old -> old {bookRating = bookRating new}
    )
  ,
    ( "as observações"
    , \new -> emptyPatch {patchNotes = Replace (bookNotes new)}
    , \new old -> old {bookNotes = bookNotes new}
    )
  ]
