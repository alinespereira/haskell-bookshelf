module Bookshelf.BookRepo.JSON.FormatSpec (spec) where

import Bookshelf.Author
import Bookshelf.Authors
import Bookshelf.Book
import Bookshelf.BookRepo.JSON.Format
import Bookshelf.Generators
import Bookshelf.ISBN
import Bookshelf.Id
import Bookshelf.Rating
import Bookshelf.ReadingStatus
import Bookshelf.Tag
import Bookshelf.Title
import Data.Aeson (Value (Null), object, (.=))
import Data.Aeson qualified as Aeson
import Data.Aeson.Types (Pair)
import Data.ByteString qualified as BS
import Data.Either (isLeft)
import Data.Foldable (for_)
import Data.Set qualified as Set
import Data.Text qualified as T
import Data.Time (UTCTime (UTCTime), fromGregorian, secondsToDiffTime)
import Data.UUID.Types qualified as UUID
import Test.Hspec
import Test.Hspec.QuickCheck (prop)
import Test.QuickCheck

spec :: Spec
spec = do
  describe "ida e volta" $
    prop "decodeBooks recupera o que encodeBooks gravou" $
      forAll genTwoUsers $ \(user, other) ->
        forAll ((++) <$> genBooks user <*> genBooks other) $ \books ->
          -- Compara o 'show', porque o 'Eq' de 'Book' ignora maiúsculas.
          fmap (map show) (decodeBooks (encodeBooks books)) `shouldBe` Right (map show books)

  describe "formato do arquivo" $ do
    it "com todos os campos preenchidos" $
      Aeson.decodeStrict (encodeBooks [dune])
        `shouldBe` Just (file 1 [duneFields])

    it "com os campos opcionais vazios" $
      Aeson.decodeStrict (encodeBooks [dune {bookData = minimalData}])
        `shouldBe` Just (file 1 [minimalFields `overriding` duneFields])

    for_ statusNames $ \(status, name) ->
      it ("grava o status " <> show status <> " como " <> show name) $
        Aeson.decodeStrict
          (encodeBooks [dune {bookData = (bookData dune) {bookReadingStatus = status}}])
          `shouldBe` Just (file 1 [["readingStatus" .= name] `overriding` duneFields])

  describe "arquivo inválido" $ do
    it "recusa o que não é JSON" $
      decodeBooks "{" `shouldSatisfy` isLeft

    it "recusa outra versão do formato" $
      decodeBooks (toBytes (file 2 [duneFields])) `shouldSatisfy` isLeft

    it "recusa dois livros do mesmo dono com o mesmo id" $
      decodeBooks (toBytes (file 1 [duneFields, ["title" .= T.pack "Outro"] `overriding` duneFields]))
        `shouldSatisfy` isLeft

    for_ invalidFields $ \(reason, field) ->
      it ("recusa um livro com " <> reason) $
        decodeBooks (toBytes (file 1 [[field] `overriding` duneFields])) `shouldSatisfy` isLeft

invalidFields :: [(String, Pair)]
invalidFields =
  [ ("título vazio", "title" .= T.empty)
  , ("lista de autores vazia", "authors" .= ([] :: [T.Text]))
  , ("um autor vazio", "authors" .= ["Frank Herbert", T.empty])
  , ("ISBN errado", "isbn" .= T.pack "9780441172710")
  , ("nota fora da escala", "rating" .= (maxRating + 1))
  , ("uma tag vazia", "tags" .= [T.empty])
  , ("status desconhecido", "readingStatus" .= T.pack "relendo")
  ]

statusNames :: [(ReadingStatus, T.Text)]
statusNames =
  [ (WantToRead, "wantToRead")
  , (Reading, "reading")
  , (Finished, "finished")
  , (Abandoned, "abandoned")
  ]

-- Exemplo -----------------------------------------------------------------

dune :: Book
dune =
  Book
    { bookId = BookId (UUID.fromWords 1 2 3 4)
    , bookOwner = UserId (UUID.fromWords 5 6 7 8)
    , bookCreatedAt = UTCTime (fromGregorian 2026 12 25) (secondsToDiffTime 3600)
    , bookData =
        minimalData
          { bookIsbn = Just (valid (mkIsbn "9780441172719"))
          , bookYear = Just 1965
          , bookTags = Set.fromList (map (valid . mkTag) ["ficção", "clássico"])
          , bookRating = Just (valid (mkRating maxRating))
          , bookNotes = Just "Emprestar para a Ana."
          }
    }

minimalData :: BookData
minimalData =
  newBookData
    (valid (mkTitle "Duna"))
    (valid (mkAuthors (map (valid . mkAuthor) ["Frank Herbert", "Brian Herbert"])))

duneFields :: [Pair]
duneFields =
  [ "id" .= T.pack "00000001-0000-0002-0000-000300000004"
  , "owner" .= T.pack "00000005-0000-0006-0000-000700000008"
  , "createdAt" .= T.pack "2026-12-25T01:00:00Z"
  , "title" .= T.pack "Duna"
  , "authors" .= [T.pack "Frank Herbert", "Brian Herbert"]
  , "isbn" .= T.pack "9780441172719"
  , "year" .= (1965 :: Int)
  , "tags" .= [T.pack "clássico", "ficção"]
  , "readingStatus" .= T.pack "wantToRead"
  , "rating" .= maxRating
  , "notes" .= T.pack "Emprestar para a Ana."
  ]

minimalFields :: [Pair]
minimalFields =
  [ "isbn" .= Null
  , "year" .= Null
  , "tags" .= ([] :: [T.Text])
  , "rating" .= Null
  , "notes" .= Null
  ]

file :: Int -> [[Pair]] -> Value
file version books = object ["version" .= version, "books" .= map object books]

-- | Troca os campos de mesmo nome. No 'object', vale o último valor de cada
-- nome.
overriding :: [Pair] -> [Pair] -> [Pair]
overriding new old = old ++ new

toBytes :: Value -> BS.ByteString
toBytes = BS.toStrict . Aeson.encode
