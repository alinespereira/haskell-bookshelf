-- | Comparações entre livros, usadas pelo serviço.
--
-- Os textos são comparados com 'Bookshelf.Text.normalizeForComparison'. O 'Eq'
-- de título e de autor não serve aqui, porque diferencia acentos.
module Bookshelf.BookMatch
  ( matchesText
  , isPossibleDuplicate
  )
where

import Bookshelf.Book (BookData)
import Data.Text qualified as T

-- | O texto buscado aparece no título ou em algum dos autores.
--
-- Pode ser só um pedaço do campo, mas tem que estar inteiro em um campo só. Uma
-- busca vazia, ou só com espaços, encontra qualquer livro.
matchesText :: T.Text -> BookData -> Bool
-- TODO: implementar (depende de normalizeForComparison).
matchesText = undefined

-- | Os dois parecem ser o mesmo livro (veja "Possível duplicado" no
-- docs/PLAN.md): têm o mesmo ISBN ou, senão, o mesmo título e algum autor em
-- comum.
--
-- O critério de coleção e número entra na etapa 3.
isPossibleDuplicate :: BookData -> BookData -> Bool
-- TODO: implementar (depende de normalizeForComparison).
isPossibleDuplicate = undefined
