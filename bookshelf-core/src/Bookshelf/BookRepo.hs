-- | Acesso aos livros guardados, como um record de funções (veja
-- docs/adr/0004).
module Bookshelf.BookRepo
  ( BookRepo (..)
  )
where

import Bookshelf.Book (Book)
import Bookshelf.BookQuery (BookQuery)
import Bookshelf.Id (BookId)

-- | Os livros de um único usuário.
--
-- Cada implementação oferece um @UserId -> BookRepo m@, então as funções não
-- recebem o usuário e nunca enxergam os livros de outro.
data BookRepo m = BookRepo
  { findBook :: BookId -> m (Maybe Book)
  -- ^ O livro com este id, ou 'Nothing' se o usuário não tem esse livro.
  , listBooks :: m [Book]
  -- ^ Todos os livros do usuário, em qualquer ordem.
  , queryBooks :: BookQuery -> m [Book]
  -- ^ Os livros do usuário que passam pela consulta, na ordem que ela pede. O
  -- resultado é sempre o mesmo de 'Bookshelf.BookQuery.applyQuery'.
  , saveBook :: Book -> m ()
  -- ^ Cria o livro ou, se o id já existe, substitui o livro inteiro. O
  -- 'Bookshelf.Book.bookOwner' deve ser o usuário do repositório: quem
  -- garante isso é o serviço.
  , deleteBook :: BookId -> m ()
  -- ^ Apaga o livro. Não faz nada se o id não existe.
  }
