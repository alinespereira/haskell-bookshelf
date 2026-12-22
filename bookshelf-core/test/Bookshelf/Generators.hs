-- | Geradores QuickCheck compartilhados entre os testes.
module Bookshelf.Generators
  ( randomizeCase,
    genWord,
    genTitleText,
    genSpaces,
  )
where

import Data.Char (toLower, toUpper)
import Data.Text qualified as T
import Test.QuickCheck

-- | Troca ao acaso cada letra por maiúscula ou minúscula.
randomizeCase :: T.Text -> Gen T.Text
randomizeCase = fmap T.pack . traverse flipCase . T.unpack
  where
    flipCase c = elements [toLower c, toUpper c]

-- | Uma palavra não vazia, só com letras do português.
genWord :: Gen T.Text
genWord = T.pack <$> listOf1 (elements letters)
  where
    letters = ['a' .. 'z'] ++ ['A' .. 'Z'] ++ "áâãàçéêíóôõúÁÂÃÀÇÉÊÍÓÔÕÚ"

-- | Uma ou mais palavras separadas por um único espaço.
genTitleText :: Gen T.Text
genTitleText = T.unwords <$> listOf1 genWord

-- | Um ou mais espaços, tabs ou quebras de linha.
genSpaces :: Gen T.Text
genSpaces = T.pack <$> listOf1 (elements " \t\n")
