-- | Nota que o usuário dá a um livro.
module Bookshelf.Rating
  ( Rating
  , RatingError (..)
  , mkRating
  , minRating
  , maxRating
  , ratingToInt
  )
where

-- | Uma nota inteira de 'minRating' a 'maxRating'. Só 'mkRating' cria uma
-- t'Rating'.
newtype Rating = Rating Int
  deriving stock (Show, Eq, Ord)

-- | Por que um número não é uma nota: está fora do intervalo. Leva o número
-- recebido e o intervalo aceito, como @(nota, (mínima, máxima))@.
newtype RatingError = RatingOutsideRange (Int, (Int, Int))
  deriving stock (Show, Eq, Ord)

-- | A menor nota.
minRating :: Int
minRating = 1

-- | A maior nota.
maxRating :: Int
maxRating = 5

-- | Valida uma nota, com 'minRating' e 'maxRating' incluídas.
mkRating :: Int -> Either RatingError Rating
mkRating r
  | minRating <= r && r <= maxRating = Right $ Rating r
  | otherwise = Left $ RatingOutsideRange (r, (minRating, maxRating))

-- | A nota como número.
ratingToInt :: Rating -> Int
ratingToInt (Rating r) = r
