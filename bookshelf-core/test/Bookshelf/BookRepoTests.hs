-- | A bateria de testes que todo repositório de livros deve passar.
--
-- O nome não termina em @Spec@ para o hspec-discover não tentar rodá-la
-- sozinha: cada implementação tem o seu @Spec@, que chama 'bookRepoTests'.
module Bookshelf.BookRepoTests (bookRepoTests) where

import Bookshelf.Book
import Bookshelf.BookRepo
import Bookshelf.Generators
import Bookshelf.Id
import Data.Foldable (for_)
import Data.List (sortOn)
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

-- | Recebe a ação que cria um armazenamento vazio. Cada caso cria o seu.
bookRepoTests :: IO (UserId -> BookRepo IO) -> Spec
bookRepoTests newRepo = do
  describe "armazenamento vazio" $
    prop "não tem livros" $
      forAll genUserId $ \user ->
        forAll genBookId $ \bid -> do
          repo <- ($ user) <$> newRepo
          listBooks repo `shouldReturn` []
          findBook repo bid `shouldReturn` Nothing

  describe "saveBook" $ do
    prop "guarda cada livro com todos os seus dados" $
      forAll genUserId $ \user ->
        forAll (genBooks user) $ \books -> do
          repo <- ($ user) <$> newRepo
          for_ books (saveBook repo)
          repo `shouldContainExactly` books

    prop "substitui o livro que tem o mesmo id e mantém os outros" $
      forAll genUserId $ \user ->
        forAll (genBooks user) $ \others ->
          forAll (genBookNotIn others user) $ \book ->
            forAll genBookData $ \newData -> do
              let edited = book {bookData = newData}
              repo <- ($ user) <$> newRepo
              for_ (book : others) (saveBook repo)
              saveBook repo edited
              repo `shouldContainExactly` (edited : others)

  describe "deleteBook" $ do
    prop "apaga só o livro com aquele id" $
      forAll genUserId $ \user ->
        forAll (genBooks user) $ \others ->
          forAll (genBookNotIn others user) $ \book -> do
            repo <- ($ user) <$> newRepo
            for_ (book : others) (saveBook repo)
            deleteBook repo (bookId book)
            findBook repo (bookId book) `shouldReturn` Nothing
            repo `shouldContainExactly` others

    prop "não faz nada se o livro não existe" $
      forAll genUserId $ \user ->
        forAll (genBooks user) $ \books ->
          forAll (genBookNotIn books user) $ \missing -> do
            repo <- ($ user) <$> newRepo
            for_ books (saveBook repo)
            deleteBook repo (bookId missing)
            repo `shouldContainExactly` books

  describe "usuários" $ do
    prop "o repositório de um usuário não vê nem apaga os livros de outro" $
      forAll genTwoUsers $ \(user, other) ->
        forAll (genBooks other) $ \otherBooks ->
          forAll (genBookNotIn otherBooks user) $ \book -> do
            repoFor <- newRepo
            for_ otherBooks (saveBook (repoFor other))
            saveBook (repoFor user) book
            repoFor user `shouldContainExactly` [book]
            for_ otherBooks $ \b -> do
              findBook (repoFor user) (bookId b) `shouldReturn` Nothing
              deleteBook (repoFor user) (bookId b)
            repoFor other `shouldContainExactly` otherBooks

    prop "os repositórios do mesmo usuário compartilham os livros" $
      forAll genUserId $ \user ->
        forAll (genBook user) $ \book -> do
          repoFor <- newRepo
          saveBook (repoFor user) book
          repoFor user `shouldContainExactly` [book]

-- | O repositório tem estes livros e nenhum outro, tanto em 'listBooks' (sem
-- olhar a ordem) quanto em 'findBook'.
--
-- Compara o 'show' dos livros, porque o 'Eq' de 'Book' ignora maiúsculas no
-- título e nos autores e deixaria passar uma mudança de grafia.
shouldContainExactly :: BookRepo IO -> [Book] -> Expectation
shouldContainExactly repo books = do
  listed <- listBooks repo
  map show (sortOn bookId listed) `shouldBe` map show (sortOn bookId books)
  for_ books $ \book -> do
    found <- findBook repo (bookId book)
    show found `shouldBe` show (Just book)
