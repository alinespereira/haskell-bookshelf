module Bookshelf.RatingSpec (spec) where

import Bookshelf.Generators
import Bookshelf.Rating
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  describe "mkRating" $ do
    it "cria uma nota válida dentro do intervalo" $
      ratingToInt <$> mkRating 4 `shouldBe` Right 4

    it "cria uma nota inválida fora do intervalo" $
      ratingToInt <$> mkRating 0 `shouldBe` Left (RatingOutsideRange (0, (minRating, maxRating)))

  describe "Eq e Ord" $ do
    it "(/=) compara corretamente notas diferentes" $
      (/=) <$> mkRating 1 <*> mkRating 4 `shouldBe` Right True

    it "(==) compara corretamente notas iguais" $
      (==) <$> mkRating 4 <*> mkRating 4 `shouldBe` Right True

    it "(compare) compara corretamente notas diferentes" $
      compare <$> mkRating 1 <*> mkRating 4 `shouldBe` Right LT

    it "(==) compara corretamente notas iguais" $
      compare <$> mkRating 4 <*> mkRating 4 `shouldBe` Right EQ

  describe "propriedades" $ do
    prop "notas válidas" $
      forAll (genValidRating minRating maxRating) $ \r ->
        ratingToInt <$> mkRating r `shouldBe` Right r

    prop "notas inválidas" $
      forAll (genInvalidRating minRating maxRating) $ \r ->
        ratingToInt <$> mkRating r `shouldBe` Left (RatingOutsideRange (r, (minRating, maxRating)))

    prop "igualdade entre notas iguais" $
      forAll (genValidRating minRating maxRating) $ \r ->
        (==) <$> mkRating r <*> mkRating r `shouldBe` Right True

    prop "igualdade entre notas diferentes" $
      forAll (genValidRating minRating maxRating) $ \r ->
        forAll (genValidRatingExcept minRating maxRating r) $ \s ->
          (==) <$> mkRating r <*> mkRating s `shouldBe` Right False

    prop "desigualdade entre notas iguais" $
      forAll (genValidRating minRating maxRating) $ \r ->
        (/=) <$> mkRating r <*> mkRating r `shouldBe` Right False

    prop "desigualdade entre notas diferentes" $
      forAll (genValidRating minRating maxRating) $ \r ->
        forAll (genValidRatingExcept minRating maxRating r) $ \s ->
          (/=) <$> mkRating r <*> mkRating s `shouldBe` Right True
