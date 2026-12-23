module Bookshelf.AuthorsSpec (spec) where

import Bookshelf.Author
import Bookshelf.Authors
import Bookshelf.Generators
import Data.List.NonEmpty qualified as NE
import Data.Text qualified as T
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  describe "mkAuthors" $ do
    it "recusa um livro sem autores" $
      mkAuthors [] `shouldBe` Left NoAuthors

    prop "mantém todos os autores, na ordem informada" $
      forAll genDistinctAuthors $ \as ->
        toTexts <$> mkAuthors as `shouldBe` Right (authorToText <$> as)

  -- Regra ainda a confirmar: o docs/PLAN.md não fala de autores repetidos.
  describe "autores repetidos" $ do
    prop "ficam só na primeira vez, com a grafia dela" $
      forAll genDistinctAuthors $ \as ->
        forAll (sublistOf as >>= traverse genSameAuthor) $ \repeated ->
          toTexts <$> mkAuthors (as ++ repeated) `shouldBe` Right (authorToText <$> as)

-- Compara os textos, porque o 'Eq' de 'Author' ignora maiúsculas.
toTexts :: Authors -> [T.Text]
toTexts = map authorToText . NE.toList . authorsToNonEmpty
