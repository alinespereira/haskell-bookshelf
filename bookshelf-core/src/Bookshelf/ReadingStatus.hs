-- | Status de leitura de um livro.
module Bookshelf.ReadingStatus
  ( ReadingStatus (..)
  )
where

-- | A situação atual do livro para o usuário, informada por ele. Não é derivada
-- das leituras (veja docs/adr/0002).
data ReadingStatus
  = -- | Quero ler. É o padrão de um livro novo.
    WantToRead
  | -- | Lendo.
    Reading
  | -- | Lido.
    Finished
  | -- | Abandonado.
    Abandoned
  deriving stock (Show, Eq, Ord, Enum, Bounded)
