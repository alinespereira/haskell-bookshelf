module Bookshelf.Generators
  ( randomizeCase
  , genWord
  , genTitleText
  , genSpaces
  , genSpacesAndHyphens
  , genTitle
  , genAuthor
  , genSameAuthor
  , genDistinctAuthors
  , genAuthors
  , genBookId
  , genUserId
  , genTwoUsers
  , genIsbn
  , genBookData
  , genBookPatch
  , genBookQuery
  , genBook
  , genBookNotIn
  , genBooks
  , valid
  , genValidRating
  , genValidRatingExcept
  , genInvalidRating
  , genRange
  , genAtMost
  , genAtLeast
  , genLessThan
  , genGreaterThan
  )
where

import Bookshelf.Author
import Bookshelf.Authors
import Bookshelf.Book
import Bookshelf.BookPatch
import Bookshelf.BookQuery
import Bookshelf.ISBN
import Bookshelf.Id
import Bookshelf.Rating (Rating, mkRating)
import Bookshelf.Rating qualified as Rating
import Bookshelf.Tag
import Bookshelf.Title
import Data.Char (toLower, toUpper)
import Data.Either (rights)
import Data.Function (on)
import Data.Kind (Constraint, Type)
import Data.List (nub, nubBy)
import Data.Set qualified as S
import Data.Text qualified as T
import Data.Time (Day (ModifiedJulianDay), UTCTime (UTCTime), secondsToDiffTime)
import Data.UUID.Types (UUID)
import Data.UUID.Types qualified as UUID
import System.Random (Random)
import Test.QuickCheck

type ArbitraryNum :: Type -> Constraint
type ArbitraryNum a = (Num a, Ord a, Arbitrary a)

randomizeCase :: T.Text -> Gen T.Text
randomizeCase = fmap T.pack . traverse flipCase . T.unpack
  where
    flipCase c = elements [toLower c, toUpper c]

genWord :: Gen T.Text
genWord = T.pack <$> listOf1 (elements letters)
  where
    letters = ['a' .. 'z'] ++ ['A' .. 'Z'] ++ "áâãàçéêíóôõúÁÂÃÀÇÉÊÍÓÔÕÚ"

genTitleText :: Gen T.Text
genTitleText = T.unwords <$> listOf1 genWord

genSpaces :: Gen T.Text
genSpaces = T.pack <$> listOf1 (elements " \t\n")

genSpacesAndHyphens :: Gen T.Text
genSpacesAndHyphens = T.pack <$> listOf1 (elements " \t\n-")

genTitle :: Gen Title
genTitle = valid . mkTitle <$> genTitleText

genAuthor :: Gen Author
genAuthor = valid . mkAuthor <$> genTitleText

-- | O mesmo autor, com outra combinação de maiúsculas e minúsculas.
genSameAuthor :: Author -> Gen Author
genSameAuthor = fmap (valid . mkAuthor) . randomizeCase . authorToText

-- | Poucos autores com nomes curtos, para os testes não ficarem lentos.
genDistinctAuthors :: Gen [Author]
genDistinctAuthors = nub <$> resize 5 (listOf1 genAuthor)

genAuthors :: Gen Authors
genAuthors = valid . mkAuthors <$> genDistinctAuthors

genUuid :: Gen UUID
genUuid = UUID.fromWords <$> chooseAny <*> chooseAny <*> chooseAny <*> chooseAny

genBookId :: Gen BookId
genBookId = BookId <$> genUuid

genUserId :: Gen UserId
genUserId = UserId <$> genUuid

genTwoUsers :: Gen (UserId, UserId)
genTwoUsers = ((,) <$> genUserId <*> genUserId) `suchThat` uncurry (/=)

genIsbn :: Gen ISBN
genIsbn = do
  prefix <- elements ["978", "979"]
  body <- T.pack <$> vectorOf 9 (elements ['0' .. '9'])
  -- Só um dos dez dígitos verificadores é válido.
  elements $ rights [mkIsbn (prefix <> body <> T.singleton d) | d <- ['0' .. '9']]

genTag :: Gen Tag
genTag = valid . mkTag <$> genWord

genRating :: Gen Rating
genRating = valid . mkRating <$> genValidRating Rating.minRating Rating.maxRating

genUtcTime :: Gen UTCTime
genUtcTime =
  UTCTime
    <$> (ModifiedJulianDay <$> genRange 50000 70000)
    <*> (secondsToDiffTime <$> genRange 0 86399)

-- | Dados com os campos opcionais ora vazios, ora preenchidos. Os textos são
-- curtos, para os testes não ficarem lentos.
genBookData :: Gen BookData
genBookData =
  resize 5 $
    BookData
      <$> genTitle
      <*> genAuthors
      <*> genMaybe genIsbn
      <*> genMaybe (genRange 1450 2100)
      <*> (S.fromList <$> listOf genTag)
      <*> elements [minBound .. maxBound]
      <*> genMaybe genRating
      <*> genMaybe genTitleText
  where
    genMaybe g = oneof [pure Nothing, Just <$> g]

-- | Uma edição em que cada campo ora muda, ora fica como está.
genBookPatch :: Gen BookPatch
genBookPatch = do
  new <- genBookData
  BookPatch
    <$> genChange (bookTitle new)
    <*> genChange (bookAuthors new)
    <*> genChange (bookIsbn new)
    <*> genChange (bookYear new)
    <*> genChange (bookTags new)
    <*> genChange (bookReadingStatus new)
    <*> genChange (bookRating new)
    <*> genChange (bookNotes new)
  where
    genChange value = elements [Keep, Replace value]

-- | Uma consulta que costuma achar alguns destes livros: a busca e as tags, quando
-- não estão vazias, vêm de um deles.
genBookQuery :: [Book] -> Gen BookQuery
genBookQuery books = do
  text <- elements ("" : "" : map (titleToText . bookTitle . bookData) books)
  statuses <- sublistOf [minBound .. maxBound]
  tags <- elements (S.empty : S.empty : map (bookTags . bookData) books)
  order <- BookOrder <$> elements [minBound .. maxBound] <*> elements [minBound .. maxBound]
  pure
    BookQuery
      { queryText = text
      , queryStatuses = S.fromList statuses
      , queryTags = tags
      , queryOrder = order
      }

genBook :: UserId -> Gen Book
genBook owner = Book <$> genBookId <*> pure owner <*> genUtcTime <*> genBookData

-- | Um livro com id diferente dos ids destes.
genBookNotIn :: [Book] -> UserId -> Gen Book
genBookNotIn books owner = genBook owner `suchThat` ((`notElem` map bookId books) . bookId)

-- | De zero a cinco livros do usuário, com ids distintos.
genBooks :: UserId -> Gen [Book]
genBooks owner = nubBy ((==) `on` bookId) <$> resize 5 (listOf (genBook owner))

-- | Extrai o valor que o gerador já garante ser válido.
valid :: (Show e) => Either e a -> a
valid = either (error . show) id

genValidRating :: Int -> Int -> Gen Int
genValidRating = genRange

genValidRatingExcept :: Int -> Int -> Int -> Gen Int
genValidRatingExcept minRating maxRating exclude =
  elements $ filter (/= exclude) [minRating .. maxRating]

genInvalidRating :: Int -> Int -> Gen Int
genInvalidRating minRating maxRating = oneof [genLessThan minRating, genGreaterThan maxRating]

genRange :: (Random a) => a -> a -> Gen a
genRange = curry choose

genAtMost :: (ArbitraryNum a) => a -> Gen a
genAtMost n = (n -) . getNonNegative <$> arbitrary

genAtLeast :: (ArbitraryNum a) => a -> Gen a
genAtLeast n = (n +) . getNonNegative <$> arbitrary

genLessThan :: (ArbitraryNum a) => a -> Gen a
genLessThan n = (n -) . getPositive <$> arbitrary

genGreaterThan :: (ArbitraryNum a) => a -> Gen a
genGreaterThan n = (n +) . getPositive <$> arbitrary
