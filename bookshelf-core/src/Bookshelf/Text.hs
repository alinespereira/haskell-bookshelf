-- | Funções de texto comuns aos campos validados.
module Bookshelf.Text
  ( collapseSpaces
  , compareIgnoringCase
  , normalizeForComparison
  , normalizeNonEmpty
  , toSlug
  )
where

import Data.Function (on)
import Data.Text qualified as T

-- | Remove os espaços das pontas e reduz os internos a um só.
collapseSpaces :: T.Text -> T.Text
collapseSpaces = T.unwords . T.words

compareIgnoringCase :: T.Text -> T.Text -> Ordering
compareIgnoringCase = compare `on` T.toCaseFold

-- | A forma de um texto usada na busca e no critério de possível duplicado:
-- textos que só diferem em maiúsculas, acentos ou espaços extras ficam iguais.
--
-- Para tirar os acentos, separe cada letra do seu acento com a normalização NFD
-- (@normalize NFD@, de "Data.Text.Normalize") e remova os acentos, que são os
-- caracteres em que 'Data.Char.isMark' é verdadeiro. Importe esse módulo com
-- @qualified@: 'normalizeNonEmpty' já tem um argumento chamado @normalize@.
normalizeForComparison :: T.Text -> T.Text
normalizeForComparison = undefined

toSlug :: T.Text -> T.Text
toSlug = T.intercalate "-" . T.words . T.toLower . T.replace "-" " "

normalizeNonEmpty :: (T.Text -> e) -> (T.Text -> T.Text) -> T.Text -> Either e T.Text
normalizeNonEmpty emptyError normalize t
  | T.null t' = Left $ emptyError t
  | otherwise = Right t'
  where
    t' = normalize t
