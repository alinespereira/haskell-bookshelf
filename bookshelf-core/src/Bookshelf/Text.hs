-- | Funções de texto comuns aos campos validados.
module Bookshelf.Text
  ( collapseSpaces
  , compareIgnoringCase
  , normalizeForComparison
  , normalizeNonEmpty
  , toSlug
  )
where

import Data.Char (isMark)
import Data.Function (on)
import Data.Text qualified as T
import Data.Text.Normalize qualified as TN

-- | Remove os espaços das pontas e reduz os internos a um só.
collapseSpaces :: T.Text -> T.Text
collapseSpaces = T.unwords . T.words

-- | Compara dois textos sem diferenciar maiúsculas. Os acentos contam.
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
normalizeForComparison = T.filter (not . isMark) . TN.normalize TN.NFKD

-- | Põe o texto em minúsculas e troca cada sequência de espaços e hifens por um
-- hífen só, sem hifens nas pontas. Os acentos ficam.
toSlug :: T.Text -> T.Text
toSlug = T.intercalate "-" . T.words . T.toLower . T.replace "-" " "

-- | Normaliza o texto e recusa o resultado vazio. O erro recebe o texto
-- original, antes da normalização.
normalizeNonEmpty :: (T.Text -> e) -> (T.Text -> T.Text) -> T.Text -> Either e T.Text
normalizeNonEmpty emptyError normalize t
  | T.null t' = Left $ emptyError t
  | otherwise = Right t'
  where
    t' = normalize t
