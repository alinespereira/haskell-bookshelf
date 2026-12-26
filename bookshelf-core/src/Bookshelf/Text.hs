-- | Funções de texto comuns aos campos validados.
module Bookshelf.Text
  ( addPrefix
  , collapseSpaces
  , compareIgnoringCase
  , normalizeNonEmpty
  , toSlug
  , removePrefix
  )
where

import Data.Function (on)
import Data.Maybe (fromMaybe)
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

removePrefix :: T.Text -> T.Text -> T.Text
removePrefix prefix input = fromMaybe input (T.stripPrefix prefix input)

addPrefix :: T.Text -> T.Text -> T.Text
addPrefix prefix input = T.intercalate " " [prefix, input]
