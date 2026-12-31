-- | Operações sobre os livros de um usuário, usadas pelas interfaces.
module Bookshelf.BookService
  ( Effects (..)
  , BookError (..)
  , createBook
  , editBook
  , removeBook
  , searchBooks
  , findPossibleDuplicates
  )
where

import Bookshelf.Book (Book, BookData)
import Bookshelf.BookPatch (BookPatch)
import Bookshelf.BookRepo (BookRepo)
import Bookshelf.Id (BookId, UserId)
import Data.Text qualified as T
import Data.Time (UTCTime)
import Data.UUID.Types (UUID)

-- | O relógio e o gerador de UUID. Nos testes, os dois são determinísticos.
data Effects m = Effects
  { currentTime :: m UTCTime
  -- ^ O instante atual.
  , generateUuid :: m UUID
  -- ^ Um UUID novo a cada chamada.
  }

-- | Por que uma operação sobre um livro falhou.
newtype BookError
  = -- | O usuário não tem um livro com este id.
    BookNotFound BookId
  deriving stock (Show, Eq)

-- | Cria um livro do usuário e devolve o livro criado, com o id e a data de
-- cadastro vindos de t'Effects'.
--
-- Recebe a função que dá o repositório de cada usuário, e não o repositório já
-- pronto, para o dono do livro ser sempre o usuário do repositório.
--
-- Não checa duplicados: antes de criar, a interface chama
-- 'findPossibleDuplicates'.
createBook :: (Monad m) => Effects m -> (UserId -> BookRepo m) -> UserId -> BookData -> m Book
-- TODO: implementar.
createBook = undefined

-- | Aplica a edição ao livro e devolve o livro editado. O id, o dono e a data
-- de cadastro não mudam.
--
-- Também não checa duplicados.
editBook :: (Monad m) => BookRepo m -> BookId -> BookPatch -> m (Either BookError Book)
-- TODO: implementar (depende de applyPatch).
editBook = undefined

-- | Apaga o livro. Ao contrário de 'Bookshelf.BookRepo.deleteBook', avisa
-- quando o livro não existe.
removeBook :: (Monad m) => BookRepo m -> BookId -> m (Either BookError ())
-- TODO: implementar.
removeBook = undefined

-- | Os livros que têm o texto no título ou em algum autor, em qualquer ordem
-- (veja 'Bookshelf.BookMatch.matchesText').
searchBooks :: (Monad m) => BookRepo m -> T.Text -> m [Book]
-- TODO: implementar (depende de matchesText).
searchBooks = undefined

-- | Os livros do acervo que parecem ser o mesmo que o destes dados, em qualquer
-- ordem (veja 'Bookshelf.BookMatch.isPossibleDuplicate').
--
-- Ao criar, passe 'Nothing'. Ao editar, passe o id do livro editado, para ele
-- não aparecer como duplicado de si mesmo, e os dados já com a edição
-- ('Bookshelf.BookPatch.applyPatch').
findPossibleDuplicates :: (Monad m) => BookRepo m -> Maybe BookId -> BookData -> m [Book]
-- TODO: implementar (depende de isPossibleDuplicate).
findPossibleDuplicates = undefined
