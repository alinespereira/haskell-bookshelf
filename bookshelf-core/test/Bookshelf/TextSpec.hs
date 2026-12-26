module Bookshelf.TextSpec (spec) where

import Bookshelf.Generators
import Bookshelf.Text
import Data.Text qualified as T
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec =
  describe "normalizeForComparison" $ do
    it "ignora acentos" $
      normalizeForComparison "Coração à Época" `shouldBe` normalizeForComparison "Coracao a Epoca"

    it "ignora a forma como o acento foi escrito" $
      -- "é" em um caractere só e "e" seguido do acento
      normalizeForComparison "\x00E9poca" `shouldBe` normalizeForComparison "e\x0301poca"

    it "diferencia textos diferentes" $
      normalizeForComparison "Duna" `shouldNotBe` normalizeForComparison "Dunas"

    prop "ignora maiúsculas" $
      forAll genTitleText $ \t ->
        forAll (randomizeCase t) $ \t' ->
          normalizeForComparison t === normalizeForComparison t'

    prop "ignora espaços extras" $
      forAll (listOf1 genWord) $ \ws ->
        forAll genSpaces $ \sep ->
          normalizeForComparison (sep <> T.intercalate sep ws <> sep)
            === normalizeForComparison (T.unwords ws)
