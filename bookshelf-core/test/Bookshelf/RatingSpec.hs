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
      ratingToInt <$> mkRating maxRating `shouldBe` Right maxRating

    it "cria uma nota inválida fora do intervalo" $
      ratingToInt <$> mkRating (minRating - 1) `shouldBe` Left (RatingOutsideRange (minRating - 1, (minRating, maxRating)))

    it "aceita todas as notas do intervalo" $
      traverse (fmap ratingToInt . mkRating) [minRating .. maxRating] `shouldBe` Right [minRating .. maxRating]

    it "recusa os vizinhos do intervalo" $ do
      mkRating (minRating - 1) `shouldBe` Left (RatingOutsideRange (minRating - 1, (minRating, maxRating)))
      mkRating (maxRating + 1) `shouldBe` Left (RatingOutsideRange (maxRating + 1, (minRating, maxRating)))

  describe "Eq e Ord" $ do
    it "(/=) compara corretamente notas diferentes" $
      (/=) <$> mkRating minRating <*> mkRating maxRating `shouldBe` Right True

    it "(==) compara corretamente notas iguais" $
      (==) <$> mkRating maxRating <*> mkRating maxRating `shouldBe` Right True

    it "(compare) compara corretamente notas diferentes" $
      compare <$> mkRating minRating <*> mkRating maxRating `shouldBe` Right LT

    it "(compare) compara corretamente notas iguais" $
      compare <$> mkRating maxRating <*> mkRating maxRating `shouldBe` Right EQ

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

    prop "a ordem das notas é a dos números" $
      forAll (genValidRating minRating maxRating) $ \r ->
        forAll (genValidRating minRating maxRating) $ \s ->
          compare <$> mkRating r <*> mkRating s `shouldBe` Right (compare r s)
