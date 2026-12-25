module Bookshelf.BookRepo.MemorySpec (spec) where

import Bookshelf.BookRepo.Memory
import Bookshelf.BookRepoTests
import Test.Hspec

spec :: Spec
spec = bookRepoTests (newMemoryBookRepo >>=)
