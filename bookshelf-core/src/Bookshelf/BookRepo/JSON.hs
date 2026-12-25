-- | Repositório de livros em um arquivo JSON.
--
-- O formato do arquivo está em "Bookshelf.BookRepo.JSON.Format".
module Bookshelf.BookRepo.JSON
  ( InvalidBookFile (..)
  , newJsonBookRepo
  )
where

import Bookshelf.BookRepo
import Bookshelf.Id (UserId)
import Control.Exception (Exception)

-- | O arquivo existe, mas o conteúdo não é válido. Leva o caminho do arquivo e
-- a mensagem de 'Bookshelf.BookRepo.JSON.Format.decodeBooks'.
data InvalidBookFile = InvalidBookFile FilePath String
  deriving stock (Show, Eq)

instance Exception InvalidBookFile

-- | Abre o arquivo e devolve o repositório de cada usuário.
--
-- Se o arquivo não existe, começa sem livros; a pasta dele já deve existir. Se
-- o conteúdo é inválido, lança 'InvalidBookFile' já ao abrir e não mexe no
-- arquivo.
--
-- Quando 'saveBook' ou 'deleteBook' termina, a mudança já está no arquivo. Para
-- uma queda no meio da gravação não estragar os dados, grave em um arquivo
-- temporário na mesma pasta e troque com 'System.Directory.renameFile'.
--
-- Só um processo usa o arquivo de cada vez (veja docs/PLAN.md).
newJsonBookRepo :: FilePath -> IO (UserId -> BookRepo IO)
newJsonBookRepo = undefined
