-- | O formato do arquivo JSON que guarda os livros, sem ler nem gravar nada.
--
-- Um arquivo com um livro:
--
-- > { "version": 1
-- > , "books":
-- >     [ { "id": "7d9f3c52-6c0e-4b0a-9a55-0f2d5b1c8e11"
-- >       , "owner": "c1a7e0de-32f4-4f0c-8f6b-2f9f8a4f7b22"
-- >       , "createdAt": "2026-12-25T22:49:47Z"
-- >       , "title": "Duna"
-- >       , "authors": ["Frank Herbert"]
-- >       , "isbn": "9780441172719"
-- >       , "year": 1965
-- >       , "tags": ["ficção"]
-- >       , "readingStatus": "wantToRead"
-- >       , "rating": 5
-- >       , "notes": "Emprestar para a Ana."
-- >       }
-- >     ]
-- > }
--
-- Os campos opcionais vazios (@isbn@, @year@, @rating@ e @notes@) são gravados
-- como @null@. Os valores de @readingStatus@ são @wantToRead@, @reading@,
-- @finished@ e @abandoned@.
module Bookshelf.BookRepo.JSON.Format
  ( encodeBooks
  , decodeBooks
  )
where

import Bookshelf.Book (Book)
import Data.ByteString (ByteString)

-- | O conteúdo do arquivo com estes livros, de todos os usuários.
encodeBooks :: [Book] -> ByteString
encodeBooks = undefined

-- | Os livros de um arquivo, ou uma mensagem que diz por que ele é inválido.
--
-- Cada campo passa pelo seu smart constructor, então um arquivo editado à mão
-- não cria um livro inválido. Uma versão diferente de 1 também é recusada.
decodeBooks :: ByteString -> Either String [Book]
decodeBooks = undefined
