module KthSmallest where

import Data.Maybe (isJust)
import State

data BinTree a = Empty | Node a (BinTree a) (BinTree a)

bst :: BinTree Int
bst =
  Node
    4
    ( Node
        2
        (Node 1 Empty Empty)
        (Node 3 Empty Empty)
    )
    (Node 7 Empty Empty)

-- DSL, domain specific language

kthSmallest :: Ord a => Int -> BinTree a -> Maybe a
kthSmallest k tree = if k > 0 then fst $ go tree k else Nothing
 where
  -- State Int (Maybe a)
  go :: Ord a => BinTree a -> Int -> (Maybe a, Int)
  go Empty k = (Nothing, k)
  go (Node root _ _) 0 = (Just root, 0)
  go (Node root left right) k
    | isJust res = result
    | otherwise =
        if kMinus1 == 0
          then (Just root, kMinus1)
          else go right kMinus1
   where
    result@(res, k') = go left k
    kMinus1 = k' - 1

kthSmallest' :: Ord a => Int -> BinTree a -> Maybe a
kthSmallest' k tree = if k > 0 then evalState (go tree) k else Nothing
 where
  go :: Ord a => BinTree a -> State Int (Maybe a)
  go Empty = pure Nothing
  go (Node root left right) = do
    lres <- go left
    modify (\x -> x - 1)

    case lres of
      Just value -> pure $ Just value
      Nothing -> do
        k <- get

        if k == 0
          then pure $ Just root
          else go right

{-
DSL:

  do
    moveUp
    moveDown
    ...
-}
