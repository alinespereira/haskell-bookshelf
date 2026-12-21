-- | ISBN validado e normalizado.
--
-- Todo ISBN passa por 'mkIsbn', que confere o dígito verificador e guarda o
-- valor sempre como ISBN-13 (veja docs/PLAN.md). Assim um ISBN-10 e a sua
-- conversão para 13 viram o mesmo valor, e o 'Eq' derivado já basta para
-- reconhecer o mesmo livro.
module Bookshelf.ISBN
  ( ISBN,
    ISBNError (..),
    mkIsbn,
    isbnToText,
    isbnToIsbn10,
  )
where

import Data.Char (digitToInt, intToDigit, isDigit)
import Data.Text qualified as T

-- | Os 13 dígitos de um ISBN-13 válido, sem hífens nem espaços.
--
-- O construtor não é exportado: a única forma de obter um 'ISBN' é
-- 'mkIsbn' (o /smart constructor/), então todo 'ISBN' é válido.
newtype ISBN = ISBN T.Text
  deriving stock (Show, Eq, Ord)

-- | Por que um texto não é um ISBN. Cada erro carrega o texto já sem
-- hífens e espaços, que é o que foi de fato analisado.
data ISBNError
  = -- | Não tem 10 nem 13 caracteres.
    InvalidISBNLength T.Text Int
  | -- | Tem caractere que não é dígito (ou um @X@ fora do fim do ISBN-10).
    InvalidISBNCharacters T.Text
  | -- | ISBN-13 que não começa com 978 nem 979.
    InvalidISBNPrefix T.Text
  | -- | O dígito verificador não confere.
    InvalidISBNCheckDigit T.Text
  deriving stock (Show, Eq)

-- | Valida um ISBN-10 ou ISBN-13, aceitando hífens e espaços em qualquer
-- posição e @x@ minúsculo como dígito verificador do ISBN-10.
mkIsbn :: T.Text -> Either ISBNError ISBN
mkIsbn raw =
  case T.length s of
    10 -> ISBN . isbn10To13 <$> validate10 s
    13 -> ISBN <$> validate13 s
    n -> Left (InvalidISBNLength s n)
  where
    s = T.toUpper (T.filter (`notElem` ['-', ' ']) raw)

-- | Os 13 dígitos, sem hífens.
isbnToText :: ISBN -> T.Text
isbnToText (ISBN s) = s

-- | O ISBN-10 equivalente. Só existe para ISBNs com prefixo 978: os de
-- prefixo 979 nasceram depois do ISBN-10.
isbnToIsbn10 :: ISBN -> Maybe T.Text
isbnToIsbn10 (ISBN s) = do
  rest <- T.stripPrefix "978" s
  let body = T.take 9 rest
  pure (T.snoc body (checkDigit10 body))

-- Validação ---------------------------------------------------------------

validate10 :: T.Text -> Either ISBNError T.Text
validate10 s
  | not (T.all isDigit body && (isDigit check || check == 'X')) =
      Left (InvalidISBNCharacters s)
  | checkDigit10 body /= check = Left (InvalidISBNCheckDigit s)
  | otherwise = Right s
  where
    body = T.init s
    check = T.last s

validate13 :: T.Text -> Either ISBNError T.Text
validate13 s
  | not (T.all isDigit s) = Left (InvalidISBNCharacters s)
  | T.take 3 s `notElem` ["978", "979"] = Left (InvalidISBNPrefix s)
  | checkDigit13 (T.init s) /= T.last s = Left (InvalidISBNCheckDigit s)
  | otherwise = Right s

-- | Recebe um ISBN-10 já validado e devolve o ISBN-13 correspondente:
-- @978@, os 9 primeiros dígitos e um novo dígito verificador.
isbn10To13 :: T.Text -> T.Text
isbn10To13 s = T.snoc body (checkDigit13 body)
  where
    body = "978" <> T.take 9 s

-- Dígitos verificadores ---------------------------------------------------

-- | Dígito verificador de um ISBN-10, dados os 9 primeiros dígitos.
--
-- Os dígitos têm pesos 10, 9, …, 2, e o verificador (peso 1) completa a
-- soma até um múltiplo de 11. Quando ele vale 10, escreve-se @X@.
checkDigit10 :: T.Text -> Char
checkDigit10 body =
  case (11 - weightedSum [10, 9 .. 2] body `mod` 11) `mod` 11 of
    10 -> 'X'
    d -> intToDigit d

-- | Dígito verificador de um ISBN-13, dados os 12 primeiros dígitos.
--
-- Os dígitos têm pesos alternados 1, 3, 1, 3, …, e o verificador completa
-- a soma até um múltiplo de 10.
checkDigit13 :: T.Text -> Char
checkDigit13 body =
  intToDigit ((10 - weightedSum (cycle [1, 3]) body `mod` 10) `mod` 10)

weightedSum :: [Int] -> T.Text -> Int
weightedSum weights = sum . zipWith (*) weights . map digitToInt . T.unpack
