-- | A descrição de uma consulta aos livros: busca, filtros e ordenação.
--
-- A consulta é um valor, e não uma função, para cada repositório poder
-- executá-la do seu jeito: os que têm os livros em memória usam 'applyQuery', e
-- o de Postgres (v2) vai traduzi-la para SQL.
module Bookshelf.BookQuery
  ( BookQuery (..)
  , BookOrder (..)
  , SortField (..)
  , SortDirection (..)
  , allBooks
  , matchesQuery
  , compareBooks
  , applyQuery
  )
where

import Bookshelf.Book (Book, BookData)
import Bookshelf.ReadingStatus (ReadingStatus)
import Bookshelf.Tag (Tag)
import Data.Set (Set)
import Data.Set qualified as S
import Data.Text qualified as T

-- | Quais livros devolver e em que ordem. Um livro precisa passar pela busca e
-- por todos os filtros.
data BookQuery = BookQuery
  { queryText :: T.Text
  -- ^ A busca por texto, com as regras de 'Bookshelf.BookMatch.matchesText'.
  -- Vazia, aceita qualquer livro.
  , queryStatuses :: Set ReadingStatus
  -- ^ O livro tem algum destes status. Vazio, aceita qualquer status.
  , queryTags :: Set Tag
  -- ^ O livro tem todas estas tags, e pode ter outras. Vazio, aceita qualquer
  -- livro, inclusive sem tags.
  , queryOrder :: BookOrder
  }
  deriving stock (Show, Eq)

-- | A ordem dos livros no resultado (veja 'compareBooks').
data BookOrder = BookOrder
  { orderField :: SortField
  , orderDirection :: SortDirection
  }
  deriving stock (Show, Eq)

-- | O critério principal da ordenação.
data SortField
  = -- | Pelo título.
    SortByTitle
  | -- | Pelo primeiro autor, com o nome como foi informado (não pelo sobrenome).
    SortByAuthor
  | -- | Pela nota.
    SortByRating
  | -- | Pela data de cadastro.
    SortByCreatedAt
  deriving stock (Show, Eq, Ord, Enum, Bounded)

-- | O sentido do critério principal.
data SortDirection
  = -- | De A a Z, da menor nota à maior, do cadastro mais antigo ao mais novo.
    Ascending
  | -- | O contrário de 'Ascending'.
    Descending
  deriving stock (Show, Eq, Ord, Enum, Bounded)

-- | Todos os livros, sem busca nem filtros, pelo título de A a Z. As outras
-- consultas podem partir desta:
--
-- > allBooks {queryStatuses = S.singleton Reading}
allBooks :: BookQuery
allBooks =
  BookQuery
    { queryText = ""
    , queryStatuses = S.empty
    , queryTags = S.empty
    , queryOrder = BookOrder {orderField = SortByTitle, orderDirection = Ascending}
    }

-- | O livro passa pela busca e por todos os filtros. A ordenação não importa
-- aqui.
matchesQuery :: BookQuery -> BookData -> Bool
-- TODO: implementar. A busca por texto já existe em Bookshelf.BookMatch.
matchesQuery = undefined

-- | Qual livro vem antes.
--
-- * Título e autor são comparados com 'Bookshelf.Text.normalizeForComparison',
--   para \"Édipo Rei\" ficar junto do E, e não depois do Z.
-- * Livros sem nota ficam sempre no fim, nos dois sentidos.
-- * Empates no critério principal são resolvidos pelo título e depois pelo id,
--   sempre em ordem crescente. Assim, a ordem não depende de como os livros
--   estavam guardados.
compareBooks :: BookOrder -> Book -> Book -> Ordering
-- TODO: implementar. Cuidado com o Descending: ele inverte só o critério
-- principal, sem mexer nos livros sem nota nem nos desempates.
compareBooks = undefined

-- | Executa a consulta em uma lista de livros: filtra com 'matchesQuery' e
-- ordena com 'compareBooks'.
applyQuery :: BookQuery -> [Book] -> [Book]
-- TODO: implementar (depende de matchesQuery e compareBooks).
applyQuery = undefined
