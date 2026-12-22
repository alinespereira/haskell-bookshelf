module Bookshelf.Generators
  ( randomizeCase,
    genWord,
    genTitleText,
    genSpaces,
    genSpacesAndHyphens,
    genValidRating,
    genValidRatingExcept,
    genInvalidRating,
    genRange,
    genAtMost,
    genAtLeast,
    genLessThan,
    genGreaterThan,
  )
where

import Data.Char (toLower, toUpper)
import Data.Kind (Constraint, Type)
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

genValidRating :: Int -> Int -> Gen Int
genValidRating = genRange

genValidRatingExcept :: Int -> Int -> Int -> Gen Int
genValidRatingExcept minRating maxRating exclude = elements $ filter (/= exclude) [minRating .. maxRating]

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
