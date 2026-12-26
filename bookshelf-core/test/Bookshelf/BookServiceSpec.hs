{-# LANGUAGE LambdaCase #-}

module Bookshelf.BookServiceSpec (spec) where

import Bookshelf.Book
import Bookshelf.BookMatch
import Bookshelf.BookPatch
import Bookshelf.BookRepo
import Bookshelf.BookRepo.Memory
import Bookshelf.BookRepoTests (shouldContainExactly)
import Bookshelf.BookService
import Bookshelf.Generators
import Bookshelf.Id
import Bookshelf.Title
import Data.Foldable (for_)
import Data.IORef (IORef, atomicModifyIORef', newIORef)
import Data.List (sortOn)
import Data.Traversable (for)
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  describe "createBook" $
    prop "guarda cada livro com id, data e dono, e devolve o livro criado" $
      forAll genTwoUsers $ \(user, other) ->
        forAll (genBooks user) $ \books -> do
          repoFor <- newMemoryBookRepo
          effects <- effectsFor books
          created <- for books (createBook effects repoFor user . bookData)
          map show created `shouldBe` map show books
          repoFor user `shouldContainExactly` books
          repoFor other `shouldContainExactly` []

  describe "editBook" $ do
    prop "aplica a edição só naquele livro e devolve o livro editado" $
      forAll genBookAndOthers $ \(book, others) ->
        forAll genBookPatch $ \patch -> do
          repo <- repoWith (bookOwner book) (book : others)
          let edited = book {bookData = applyPatch patch (bookData book)}
          result <- editBook repo (bookId book) patch
          fmap show result `shouldBe` Right (show edited)
          repo `shouldContainExactly` (edited : others)

    prop "dá erro e não muda nada se o livro não existe" $
      forAll genBookAndOthers $ \(missing, others) ->
        forAll genBookPatch $ \patch -> do
          repo <- repoWith (bookOwner missing) others
          editBook repo (bookId missing) patch
            `shouldReturn` Left (BookNotFound (bookId missing))
          repo `shouldContainExactly` others

  describe "removeBook" $ do
    prop "apaga só aquele livro" $
      forAll genBookAndOthers $ \(book, others) -> do
        repo <- repoWith (bookOwner book) (book : others)
        removeBook repo (bookId book) `shouldReturn` Right ()
        repo `shouldContainExactly` others

    prop "dá erro e não muda nada se o livro não existe" $
      forAll genBookAndOthers $ \(missing, others) -> do
        repo <- repoWith (bookOwner missing) others
        removeBook repo (bookId missing) `shouldReturn` Left (BookNotFound (bookId missing))
        repo `shouldContainExactly` others

  describe "searchBooks" $ do
    prop "devolve só os livros que têm o texto" $
      forAll genBookAndOthers $ \(book, others) -> do
        let query = titleToText (bookTitle (bookData book))
        repo <- repoWith (bookOwner book) (book : others)
        found <- searchBooks repo query
        found `shouldBeBooks` filter (matchesText query . bookData) (book : others)

    prop "devolve todos os livros se o texto é vazio" $
      forAll genBookAndOthers $ \(book, others) -> do
        repo <- repoWith (bookOwner book) (book : others)
        found <- searchBooks repo ""
        found `shouldBeBooks` (book : others)

  describe "findPossibleDuplicates" $ do
    prop "ao criar, devolve só os livros que parecem ser o mesmo" $
      forAll genBookAndOthers $ \(book, others) -> do
        repo <- repoWith (bookOwner book) (book : others)
        found <- findPossibleDuplicates repo Nothing (bookData book)
        found `shouldBeBooks` filter (isPossibleDuplicate (bookData book) . bookData) (book : others)

    prop "ao editar, deixa de fora só o próprio livro" $
      forAll genBookAndOthers $ \(book, others) ->
        forAll (genBookNotIn (book : others) (bookOwner book)) $ \other -> do
          let copy = other {bookData = bookData book}
          repo <- repoWith (bookOwner book) (book : copy : others)
          found <- findPossibleDuplicates repo (Just (bookId book)) (bookData book)
          found
            `shouldBeBooks` filter (isPossibleDuplicate (bookData book) . bookData) (copy : others)

-- | Um livro e outros do mesmo usuário, todos com ids distintos.
genBookAndOthers :: Gen (Book, [Book])
genBookAndOthers = do
  user <- genUserId
  others <- genBooks user
  book <- genBookNotIn others user
  pure (book, others)

-- | O repositório em memória de um usuário, com estes livros.
repoWith :: UserId -> [Book] -> IO (BookRepo IO)
repoWith user books = do
  repoFor <- newMemoryBookRepo
  for_ books (saveBook (repoFor user))
  pure (repoFor user)

-- | Um relógio e um gerador de UUID que dão, em ordem, as datas e os ids destes
-- livros.
effectsFor :: [Book] -> IO (Effects IO)
effectsFor books = do
  times <- newIORef (map bookCreatedAt books)
  uuids <- newIORef [uuid | Book {bookId = BookId uuid} <- books]
  pure Effects {currentTime = next "currentTime" times, generateUuid = next "generateUuid" uuids}

next :: String -> IORef [a] -> IO a
next name ref =
  atomicModifyIORef' ref $ \case
    [] -> error (name <> ": usado mais de uma vez por livro")
    x : xs -> (xs, x)

-- | Os mesmos livros, em qualquer ordem. Compara o 'show' pelo mesmo motivo que
-- 'shouldContainExactly'.
shouldBeBooks :: [Book] -> [Book] -> Expectation
shouldBeBooks actual expected =
  map show (sortOn bookId actual) `shouldBe` map show (sortOn bookId expected)
