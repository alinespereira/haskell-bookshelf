module Bookshelf.BookRepo.JSONSpec (spec) where

import Bookshelf.Book
import Bookshelf.BookRepo
import Bookshelf.BookRepo.JSON
import Bookshelf.BookRepoTests
import Bookshelf.Generators
import Data.ByteString qualified as BS
import Data.Foldable (for_)
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  bookRepoTests $ \test -> withTempFile $ \path -> newJsonBookRepo path >>= test

  describe "arquivo" $ do
    prop "guarda as mudanças para a próxima vez que for aberto" $
      forAll genTwoUsers $ \(user, other) ->
        forAll (genBooks user) $ \books ->
          forAll (genBookNotIn books user) $ \deleted ->
            forAll (genBook other) $ \otherBook ->
              withTempFile $ \path -> do
                first <- newJsonBookRepo path
                for_ (deleted : books) (saveBook (first user))
                saveBook (first other) otherBook

                second <- newJsonBookRepo path
                deleteBook (second user) (bookId deleted)

                third <- newJsonBookRepo path
                third user `shouldContainExactly` books
                third other `shouldContainExactly` [otherBook]

    it "com conteúdo inválido, dá erro ao abrir e continua como estava" $
      withTempFile $ \path -> do
        BS.writeFile path "{ \"version\": 1, \"books\": ["
        newJsonBookRepo path `shouldThrow` \(InvalidBookFile errorPath _) -> errorPath == path
        BS.readFile path `shouldReturn` "{ \"version\": 1, \"books\": ["

-- | O caminho de um arquivo que ainda não existe, em uma pasta temporária que
-- é apagada no fim do teste.
withTempFile :: (FilePath -> IO a) -> IO a
withTempFile test = withSystemTempDirectory "bookshelf" $ \dir -> test (dir </> "books.json")
