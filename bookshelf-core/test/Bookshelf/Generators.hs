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
import Bookshelf.Title
import Data.Char (toLower, toUpper)
import Data.Kind (Constraint, Type)
import Data.List (nub)
import Data.Text qualified as T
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
