-- | Funções de texto comuns aos campos validados.
module Bookshelf.Text
  ( collapseSpaces,
    compareIgnoringCase,
    normalizeNonEmpty,
    toSlug,
  )
where

import Data.Function (on)
import Data.Text qualified as T

-- | Remove os espaços das pontas e reduz os internos a um só.
collapseSpaces :: T.Text -> T.Text
collapseSpaces = T.unwords . T.words

compareIgnoringCase :: T.Text -> T.Text -> Ordering
compareIgnoringCase = compare `on` T.toCaseFold

toSlug :: T.Text -> T.Text
toSlug = T.intercalate "-" . T.words . T.toLower . T.replace "-" " "

normalizeNonEmpty :: (T.Text -> e) -> (T.Text -> T.Text) -> T.Text -> Either e T.Text
normalizeNonEmpty emptyError normalize t
  | T.null t' = Left $ emptyError t
  | otherwise = Right t'
  where
    t' = normalize t
