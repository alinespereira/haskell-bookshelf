module Bookshelf.TitleSpec (spec) where

import Bookshelf.Generators
import Bookshelf.Title
import Data.Text qualified as T
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  describe "mkTitle" $ do
    it "aceita um texto não vazio" $
      titleToText <$> mkTitle "Duna" `shouldBe` Right "Duna"

    it "remove espaços no início e no fim" $
      titleToText <$> mkTitle "    Duna      " `shouldBe` Right "Duna"

    it "remove espaços quaisquer no início e no fim" $
      titleToText <$> mkTitle "\t\tDuna\n\n\t" `shouldBe` Right "Duna"

    it "remove espaços múltiplos entre palavras" $
      titleToText <$> mkTitle "O  Hobbit" `shouldBe` Right "O Hobbit"

    it "remove espaços múltiplos quaisquer entre palavras" $
      titleToText <$> mkTitle "  O \t\n Hobbit " `shouldBe` Right "O Hobbit"

    it "aceita um texto formado somente por números" $
      titleToText <$> mkTitle "1984" `shouldBe` Right "1984"

    it "não aceita texto vazio" $
      mkTitle "" `shouldBe` Left (EmptyTitle "")

    it "não aceita texto somente com espaços" $
      mkTitle "         " `shouldBe` Left (EmptyTitle "         ")

    it "não aceita texto sem conteúdo" $
      mkTitle "   \t\r\n\n\n" `shouldBe` Left (EmptyTitle "   \t\r\n\n\n")

  describe "Eq e Ord" $ do
    it "diferencia títulos diferentes" $
      mkTitle "Duna" `shouldNotBe` mkTitle "Emma"

    it "diferencia acentos" $
      mkTitle "Época" `shouldNotBe` mkTitle "Epoca"

    it "compare também ignora maiúsculas" $
      (compare <$> mkTitle "Duna" <*> mkTitle "DUNA") `shouldBe` Right EQ

  describe "propriedades" $ do
    prop "insensível ao caso em ==" $
      forAll genTitleText $ \t ->
        forAll (randomizeCase t) $ \t' ->
          mkTitle t === mkTitle t'

    prop "reduz espaços internos a um só" $
      forAll (listOf1 genWord) $ \ws ->
        forAll genSpaces $ \sep ->
          (titleToText <$> mkTitle (T.intercalate sep ws))
            `shouldBe` Right (T.unwords ws)
