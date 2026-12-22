module Bookshelf.TagSpec (spec) where

import Bookshelf.Generators
import Bookshelf.Tag
import Data.Text qualified as T
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  describe "mkTag" $ do
    it "passa para minúsculas e mantém os acentos" $
      tagToText <$> mkTag "Ficção" `shouldBe` Right "ficção"

    it "troca espaços quaisquer entre palavras por um hífen e remove os das pontas" $
      tagToText <$> mkTag "  Ficção \t\n Científica " `shouldBe` Right "ficção-científica"

    it "mantém o hífen entre palavras" $
      tagToText <$> mkTag "sci-fi" `shouldBe` Right "sci-fi"

    it "aceita um texto formado somente por números" $
      tagToText <$> mkTag "2024" `shouldBe` Right "2024"

    it "não aceita texto vazio" $
      mkTag "" `shouldBe` Left (EmptyTag "")

    it "não aceita texto somente com espaços" $
      mkTag "   \t\r\n\n" `shouldBe` Left (EmptyTag "   \t\r\n\n")

  describe "Eq" $ do
    it "diferencia tags diferentes" $
      mkTag "ficção" `shouldNotBe` mkTag "trabalho"

    it "diferencia acentos" $
      mkTag "ficção" `shouldNotBe` mkTag "ficcao"

  -- Regra ainda a confirmar: o docs/PLAN.md só fala de espaços internos.
  describe "hifens seguidos e nas pontas" $ do
    it "reduz espaços e hifens seguidos a um hífen só" $ do
      tagToText <$> mkTag "sci - fi" `shouldBe` Right "sci-fi"
      tagToText <$> mkTag "sci--fi" `shouldBe` Right "sci-fi"

    it "remove hifens nas pontas" $
      tagToText <$> mkTag "- sci-fi-" `shouldBe` Right "sci-fi"

    it "não aceita texto somente com hifens e espaços" $ do
      mkTag "-" `shouldBe` Left (EmptyTag "-")
      mkTag " - " `shouldBe` Left (EmptyTag " - ")

    prop "espaços e hifens quaisquer entre palavras viram um hífen só" $
      forAll (listOf1 genWord) $ \ws ->
        forAll genSpacesAndHyphens $ \sep ->
          (tagToText <$> mkTag (T.intercalate sep ws))
            `shouldBe` Right (T.toLower (T.intercalate "-" ws))

  describe "propriedades" $ do
    prop "insensível ao caso" $
      forAll genTitleText $ \t ->
        forAll (randomizeCase t) $ \t' ->
          mkTag t === mkTag t'

    prop "espaços quaisquer entre palavras viram um hífen só" $
      forAll (listOf1 genWord) $ \ws ->
        forAll genSpaces $ \sep ->
          (tagToText <$> mkTag (T.intercalate sep ws))
            `shouldBe` Right (T.toLower (T.intercalate "-" ws))

    prop "o texto de uma tag volta à mesma tag" $
      forAll genTitleText $ \t ->
        (mkTag . tagToText =<< mkTag t) === mkTag t
