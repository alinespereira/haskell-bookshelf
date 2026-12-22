-- | Identificadores das entidades do domínio.
--
-- Os construtores são exportados porque qualquer UUID é um identificador
-- válido. Quem gera os UUIDs é o serviço (veja docs/adr/0003).
module Bookshelf.Id
  ( BookId (..)
  , UserId (..)
  )
where

import Data.UUID.Types (UUID)

newtype BookId = BookId UUID
  deriving stock (Show, Eq, Ord)

newtype UserId = UserId UUID
  deriving stock (Show, Eq, Ord)
