module Bookshelf.ISBNSpec (spec) where

import Bookshelf.ISBN
import Data.Char (digitToInt, intToDigit, isDigit)
import Data.Either (isLeft)
import Data.Text qualified as T
import Test.Hspec
import Test.QuickCheck

spec :: Spec
spec = do
  describe "mkIsbn" $ do
    it "aceita um ISBN-13 válido" $
      isbnToText <$> mkIsbn "9780306406157" `shouldBe` Right "9780306406157"

    it "aceita hífens e espaços em qualquer posição" $
      isbnToText <$> mkIsbn " 978-0-306 40615-7 " `shouldBe` Right "9780306406157"

    it "guarda um ISBN-10 como ISBN-13" $
      isbnToText <$> mkIsbn "0-306-40615-2" `shouldBe` Right "9780306406157"

    it "trata um ISBN-10 e a sua conversão para 13 como o mesmo ISBN" $
      mkIsbn "0306406152" `shouldBe` mkIsbn "9780306406157"

    it "aceita X como dígito verificador do ISBN-10, maiúsculo ou minúsculo" $ do
      isbnToText <$> mkIsbn "080442957X" `shouldBe` Right "9780804429573"
      mkIsbn "080442957x" `shouldBe` mkIsbn "080442957X"

    it "aceita ISBN-13 com prefixo 979" $
      isbnToText <$> mkIsbn "979-10-90636-07-1" `shouldBe` Right "9791090636071"

    it "recusa tamanho diferente de 10 e 13" $ do
      mkIsbn "" `shouldBe` Left (InvalidISBNLength "" 0)
      mkIsbn "978-0-306" `shouldBe` Left (InvalidISBNLength "9780306" 7)

    it "recusa caracteres que não são dígitos" $ do
      mkIsbn "03064O6152" `shouldBe` Left (InvalidISBNCharacters "03064O6152")
      mkIsbn "97803064O6157" `shouldBe` Left (InvalidISBNCharacters "97803064O6157")

    it "recusa X fora do fim do ISBN-10 e em ISBN-13" $ do
      mkIsbn "X306406152" `shouldBe` Left (InvalidISBNCharacters "X306406152")
      mkIsbn "978030640615X" `shouldBe` Left (InvalidISBNCharacters "978030640615X")

    it "recusa ISBN-13 sem prefixo 978 ou 979" $
      mkIsbn "9770306406157" `shouldBe` Left (InvalidISBNPrefix "9770306406157")

    it "recusa dígito verificador errado" $ do
      mkIsbn "0306406153" `shouldBe` Left (InvalidISBNCheckDigit "0306406153")
      mkIsbn "9780306406158" `shouldBe` Left (InvalidISBNCheckDigit "9780306406158")

  describe "isbnToIsbn10" $ do
    it "devolve o ISBN-10 de um ISBN com prefixo 978" $
      isbnToIsbn10 <$> mkIsbn "9780804429573" `shouldBe` Right (Just "080442957X")

    it "não existe ISBN-10 para o prefixo 979" $
      isbnToIsbn10 <$> mkIsbn "9791090636071" `shouldBe` Right Nothing

  describe "propriedades" $ do
    it "todo ISBN-10 válido é aceito e vira um ISBN-13 válido" $
      forAll genIsbn10 $ \i10 ->
        case mkIsbn i10 of
          Left err -> counterexample (show err) False
          Right isbn -> property (isValid13 (isbnToText isbn))

    it "um ISBN-10 e a sua conversão para 13 são o mesmo ISBN" $
      forAll genIsbn10 $ \i10 ->
        (mkIsbn . isbnToText =<< mkIsbn i10) === mkIsbn i10

    it "converter para 13 e voltar para 10 devolve o ISBN-10 original" $
      forAll genIsbn10 $ \i10 ->
        (isbnToIsbn10 <$> mkIsbn i10) === Right (Just i10)

    it "hífens e espaços não mudam o resultado" $
      forAll genIsbn13 $ \i13 ->
        forAll (sprinkle i13) $ \formatted ->
          mkIsbn formatted === mkIsbn i13

    it "trocar um único dígito de um ISBN-13 sempre é detectado" $
      forAll genIsbn13 $ \i13 ->
        forAll (changeOneDigit i13) $ \typo ->
          counterexample (T.unpack typo) (isLeft (mkIsbn typo))

    it "trocar um único dígito de um ISBN-10 sempre é detectado" $
      forAll genIsbn10 $ \i10 ->
        forAll (changeOneDigit i10) $ \typo ->
          counterexample (T.unpack typo) (isLeft (mkIsbn typo))

-- Oráculos: a definição dos dígitos verificadores escrita de novo, do jeito
-- mais direto, para não testar o módulo contra ele mesmo.

isValid10 :: T.Text -> Bool
isValid10 s =
  T.length s == 10
    && sum (zipWith (*) [10, 9 .. 1] (map value (T.unpack s))) `mod` 11 == 0
  where
    value 'X' = 10
    value c = digitToInt c

isValid13 :: T.Text -> Bool
isValid13 s =
  T.length s == 13
    && T.all isDigit s
    && sum (zipWith (*) (cycle [1, 3]) (map digitToInt (T.unpack s))) `mod` 10 == 0

-- Geradores ---------------------------------------------------------------

genDigits :: Int -> Gen String
genDigits n = vectorOf n (intToDigit <$> chooseInt (0, 9))

-- | Nove dígitos ao acaso mais o verificador que satisfaz o oráculo (há
-- exatamente um; 'elements' só evita o 'head' parcial).
genIsbn10 :: Gen T.Text
genIsbn10 = do
  body <- genDigits 9
  elements [s | c <- "0123456789X", let s = T.pack (body ++ [c]), isValid10 s]

genIsbn13 :: Gen T.Text
genIsbn13 = do
  prefix <- elements ["978", "979"]
  body <- genDigits 9
  elements [s | c <- ['0' .. '9'], let s = T.pack (prefix ++ body ++ [c]), isValid13 s]

-- | Espalha hífens e espaços pelo texto.
sprinkle :: T.Text -> Gen T.Text
sprinkle = fmap (T.pack . concat) . traverse withSeparator . T.unpack
  where
    withSeparator c = do
      sep <- frequency [(3, pure ""), (1, pure "-"), (1, pure " ")]
      pure (c : sep)

-- | Troca um dígito (fora o @X@) por outro dígito diferente.
changeOneDigit :: T.Text -> Gen T.Text
changeOneDigit s = do
  i <- chooseInt (0, T.length s - 1) `suchThat` (\j -> T.index s j /= 'X')
  new <- elements ['0' .. '9'] `suchThat` (/= T.index s i)
  pure (T.take i s <> T.singleton new <> T.drop (i + 1) s)
