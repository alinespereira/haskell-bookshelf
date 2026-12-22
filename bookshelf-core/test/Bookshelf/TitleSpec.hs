module Bookshelf.TitleSpec (spec) where

import Bookshelf.Title
import Data.Char (toLower, toUpper)
import Data.Either (isLeft)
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
      mkTitle "" `shouldSatisfy` isLeft

    it "não aceita texto somente com espaços" $
      mkTitle "         " `shouldSatisfy` isLeft

    it "não aceita texto sem conteúdo" $
      mkTitle "   \t\r\n\n\n" `shouldSatisfy` isLeft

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
