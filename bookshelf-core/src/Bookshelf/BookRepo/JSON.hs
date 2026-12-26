-- | Repositório de livros em um arquivo JSON.
--
-- O formato do arquivo está em "Bookshelf.BookRepo.JSON.Format".
module Bookshelf.BookRepo.JSON
  ( InvalidBookFile (..)
  , newJsonBookRepo
  )
where

import Bookshelf.BookRepo
import Bookshelf.BookRepo.JSON.Format (decodeBooks, encodeBooks)
import Bookshelf.BookRepo.Store
import Bookshelf.Id (UserId)
import Control.Concurrent.MVar
import Control.Exception (Exception, throwIO)
import Control.Exception.Base (tryJust)
import Control.Monad (guard)
import Data.ByteString qualified as BS
import Data.Map qualified as Map
import System.Directory (renameFile)
import System.IO.Error (isDoesNotExistError)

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
newJsonBookRepo path = do
  store <- newMVar =<< loadStore path
  pure (jsonBookRepo path store)

jsonBookRepo :: FilePath -> MVar Store -> UserId -> BookRepo IO
jsonBookRepo path store userId =
  BookRepo
    { findBook = \bookId -> storeFindBook bookId userId <$> readMVar store
    , listBooks = storeListBooks userId <$> readMVar store
    , saveBook = \book -> modifyMVar_ store (update (storeSaveBook book userId) path)
    , deleteBook = \bookId -> modifyMVar_ store (update (storeDeleteBook bookId userId) path)
    }
  where
    update :: (Store -> Store) -> FilePath -> Store -> IO Store
    update f p s = do
      let s' = f s
      _ <- writeStore p s'
      pure s'

loadStore :: FilePath -> IO Store
loadStore path = do
  result <- tryJust (guard . isDoesNotExistError) (BS.readFile path)
  case result of
    Left () -> pure Map.empty
    Right content ->
      either
        (throwIO . InvalidBookFile path)
        (pure . storeFromBooks)
        (decodeBooks content)

writeStore :: FilePath -> Store -> IO ()
writeStore path store = do
  result <- tryJust (guard . isDoesNotExistError) (BS.readFile path)
  case result of
    Left () -> BS.writeFile path (encodeBooks (storeToBooks store))
    Right _ -> do
      let tmp = path <> ".tmp"
      _ <- BS.writeFile tmp (encodeBooks (storeToBooks store))
      renameFile tmp path
