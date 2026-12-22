module Bookshelf.AuthorSpec (spec) where

import Bookshelf.Author
import Bookshelf.Generators
import Data.Text qualified as T
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  describe "mkAuthor" $ do
    it "aceita um texto não vazio" $
      authorToText <$> mkAuthor "Ursula K. Le Guin" `shouldBe` Right "Ursula K. Le Guin"

    it "remove espaços quaisquer no início e no fim" $
      authorToText <$> mkAuthor " \tMachado de Assis\n\n " `shouldBe` Right "Machado de Assis"

    it "reduz espaços quaisquer entre palavras a um só" $
      authorToText <$> mkAuthor "Machado  de \t\n Assis" `shouldBe` Right "Machado de Assis"

    it "não aceita texto vazio" $
      mkAuthor "" `shouldBe` Left (EmptyAuthor "")

    it "não aceita texto somente com espaços" $
      mkAuthor "   \t\r\n\n" `shouldBe` Left (EmptyAuthor "   \t\r\n\n")

  describe "Eq e Ord" $ do
    it "diferencia autores diferentes" $
      mkAuthor "Machado de Assis" `shouldNotBe` mkAuthor "Clarice Lispector"

    it "diferencia acentos" $
      mkAuthor "José Saramago" `shouldNotBe` mkAuthor "Jose Saramago"

    it "compare também ignora maiúsculas" $
      (compare <$> mkAuthor "Clarice Lispector" <*> mkAuthor "CLARICE LISPECTOR")
        `shouldBe` Right EQ

  describe "propriedades" $ do
    prop "insensível ao caso em ==" $
      forAll genTitleText $ \t ->
        forAll (randomizeCase t) $ \t' ->
          mkAuthor t === mkAuthor t'

    prop "reduz espaços internos a um só" $
      forAll (listOf1 genWord) $ \ws ->
        forAll genSpaces $ \sep ->
          (authorToText <$> mkAuthor (T.intercalate sep ws))
            `shouldBe` Right (T.unwords ws)
