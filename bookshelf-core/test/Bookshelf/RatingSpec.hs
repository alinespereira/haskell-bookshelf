module Bookshelf.RatingSpec (spec) where

import Bookshelf.Generators
import Bookshelf.Rating
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  describe "mkRating" $ do
    it "aceita todas as notas do intervalo" $
      traverse (fmap ratingToInt . mkRating) [minRating .. maxRating]
        `shouldBe` Right [minRating .. maxRating]

    it "recusa os vizinhos do intervalo" $ do
      mkRating (minRating - 1)
        `shouldBe` Left (RatingOutsideRange (minRating - 1, (minRating, maxRating)))
      mkRating (maxRating + 1)
        `shouldBe` Left (RatingOutsideRange (maxRating + 1, (minRating, maxRating)))

  describe "propriedades" $ do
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

    prop "a ordem das notas é a dos números" $
      forAll (genValidRating minRating maxRating) $ \r ->
        forAll (genValidRating minRating maxRating) $ \s ->
          compare <$> mkRating r <*> mkRating s `shouldBe` Right (compare r s)
