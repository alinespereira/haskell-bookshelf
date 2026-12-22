module Bookshelf.Rating
  ( Rating,
    RatingError (..),
    mkRating,
    minRating,
    maxRating,
    ratingToInt,
  )
where

newtype Rating = Rating Int
  deriving stock (Show, Eq, Ord)

newtype RatingError = RatingOutsideRange (Int, (Int, Int))
  deriving stock (Show, Eq, Ord)

minRating :: Int
minRating = 1

maxRating :: Int
maxRating = 5

mkRating :: Int -> Either RatingError Rating
mkRating r
  | minRating <= r && r <= maxRating = Right $ Rating r
  | otherwise = Left $ RatingOutsideRange (r, (minRating, maxRating))

ratingToInt :: Rating -> Int
ratingToInt (Rating r) = r
