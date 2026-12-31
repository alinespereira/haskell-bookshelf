-- | Comparações entre livros, usadas pelo serviço.
--
-- Os textos são comparados com 'Bookshelf.Text.normalizeForComparison'. O 'Eq'
-- de título e de autor não serve aqui, porque diferencia acentos.
module Bookshelf.BookMatch
  ( matchesText
  , isPossibleDuplicate
  )
where

import Bookshelf.Author (authorToText)
import Bookshelf.Authors (authorsToNonEmpty)
import Bookshelf.Book (BookData (..))
import Bookshelf.Text (normalizeForComparison)
import Bookshelf.Title (titleToText)
import Data.List.NonEmpty qualified as NE
import Data.Maybe (isJust)
import Data.Text qualified as T

-- | O texto buscado aparece no título ou em algum dos autores.
--
-- Pode ser só um pedaço do campo, mas tem que estar inteiro em um campo só. Uma
-- busca vazia, ou só com espaços, encontra qualquer livro.
matchesText :: T.Text -> BookData -> Bool
matchesText query bookData =
  matchesTitle query bookData || matchesAnyAuthor query bookData

matchesTitle :: T.Text -> BookData -> Bool
matchesTitle query (BookData {bookTitle = title}) = query' `T.isInfixOf` normalizeForComparison (titleToText title)
  where
    query' = normalizeForComparison query

matchesAnyAuthor :: T.Text -> BookData -> Bool
matchesAnyAuthor query (BookData {bookAuthors = authors}) = any (T.isInfixOf query' . normalizeForComparison) authors'
  where
    authors' = fmap authorToText . NE.toList . authorsToNonEmpty $ authors
    query' = normalizeForComparison query

-- | Os dois parecem ser o mesmo livro (veja "Possível duplicado" no
-- docs/PLAN.md): têm o mesmo ISBN ou, senão, o mesmo título e algum autor em
-- comum.
--
-- O critério de coleção e número entra na etapa 3.
isPossibleDuplicate :: BookData -> BookData -> Bool
-- TODO: implementar (depende de normalizeForComparison).
isPossibleDuplicate bookData1 bookData2 = sameIsbn || (sameTitle && sharesAuthor)
  where
    sameIsbn = isJust (bookIsbn bookData1) && bookIsbn bookData1 == bookIsbn bookData2
    sameTitle = normalizedTitle bookData1 == normalizedTitle bookData2
    sharesAuthor = any (`elem` authorsToList bookData2) (authorsToList bookData1)
    normalizedTitle = normalizeForComparison . titleToText . bookTitle
    authorsToList = fmap authorToText . NE.toList . authorsToNonEmpty . bookAuthors
