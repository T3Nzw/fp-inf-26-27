module Solutions where

import Data.Char (toLower)
import Data.List (intercalate)

-- задача 01
cleanup :: String -> Char -> (String -> Bool) -> String
cleanup s delim p = intercalate [delim] $ go s
 where
  go :: String -> [String]
  go "" = []
  go str =
    let (s', rest) = span (/= delim) str
        rest' = dropWhile (== delim) rest
     in if not (null s') && p s' then s' : go rest' else go rest'

-- задача 02

example :: CTree
example =
  CQuestion
    "Има ли пера?"
    ( CQuestion
        "Може ли да лети?"
        (CObj "Гълъб")
        (CObj "Пингвин")
    )
    ( CQuestion
        "Има ли перки?"
        (CObj "Делфин")
        (CObj "Куче")
    )

-- а)
data CTree = CObj String | CQuestion String CTree CTree

-- б)
questions :: CTree -> [String]
questions (CQuestion q y n) = [q] ++ questions y ++ questions n
questions _ = []

-- в)
attributes :: CTree -> String -> [(String, Bool)]
attributes = go []
 where
  go :: [(String, Bool)] -> CTree -> String -> [(String, Bool)]
  go path (CObj n) name = if name == n then path else []
  go path (CQuestion q y n) name = go yesPath y name ++ go noPath n name
   where
    yesPath = path ++ [(q, True)]
    noPath = path ++ [(q, False)]

-- г)
classify :: CTree -> IO String
classify (CObj name) = pure name
classify t@(CQuestion q y n) = do
  putStrLn q
  ans <- map toLower <$> getLine

  branch <- case ans of
    "yes" -> pure y
    "no" -> pure n
    _ -> putStrLn "Invalid answer. Please try again" >> pure t

  classify branch

-- задача 03

data BinTree a = Empty | Node a (BinTree a) (BinTree a)

instance Functor BinTree where
  fmap _ Empty = Empty
  fmap f (Node root left right) =
    Node (f root) (fmap f left) (fmap f right)

instance Applicative BinTree where
  pure x = Node x (pure x) (pure x)

  Node f fl fr <*> Node x l r =
    Node (f x) (fl <*> l) (fr <*> r)
  _ <*> _ = Empty

sumTrees :: Num a => BinTree a -> BinTree a -> BinTree a
-- sumTrees t1 t2 = (+) <$> t1 <*> t2
sumTrees t1 t2 = liftA2 (+) t1 t2

{-

Обяснение защо pure е имплементирано така:

В зависимост от интерпретацията за апликативен функтор
за двоично дърво, имаме 2 възможности:
- правим сечение на дървета;
- правим Декартово произведение на дървета.

Ако правихме Декартово произведение, щяхме да
имплементираме pure като:

pure x = Node x Empty Empty (#)

Но в нашия случай правим сечение на дървета.
За да бъде някакъв тип апликативен функтор,
той трябва да изпълнява следните 4 закона:

1. pure id <*> u = u (идентитет)
2. pure (.) <*> u <*> v <*> w = u <*> (v <*> w) (композиция)
3. pure f <*> pure x = pure (f x) (хомоморфизъм)
4. u <*> pure x = pure ($ x) <*> u (размяна)

Ще дадем контрапример защо горната дефиниция на pure като листо (#)
не образува апликативен функтор:

- pure id <*> Empty
-   = Node id Empty Empty <*> Empty
-   = Empty (ok)

- pure id <*> Node x Empty Empty
-   = Node id Empty Empty <*> Node x Empty Empty
-   = Node x Empty Empty (ok)

но

- pure id <*> Node x (Node y Empty Empty) Empty
-   = Node id Empty Empty <*> Node x (Node y Empty Empty) Empty
-   = Node x Empty Empty (различно от първоначалното дърво)

Тоест, не може това да бъде апликативен функтор.

Ще проверим, че 4-те закона са в сила за нашата имплементация.
Тъй като pure създава безкрайно дърво, равенствата с pure
се приемат по коиндукция.

Бележка: (<*>) е лявоасоциативен и ще пропускаме скобите с цел четимост.

1. pure id <*> Empty = Empty (ok)
   pure id <*> Node x l r
     = Node id (pure id) (pure id) <*> Node x l r
     = Node (id x) (pure id <*> l) (pure id <*> r)
     = Node x l r (ok)

2. pure (.) <*> Empty <*> Empty <*> Empty
     = Node (.) (pure (.)) (pure (.)) <*> Empty <*> Empty <*> Empty
     = Empty <*> Empty <*> Empty
     = Empty <*> Empty
     = Empty
     = Empty <*> Empty
     = Empty <*> (Empty <*> Empty)

   Останалите 6 случая, в които имаме поне едно празно дърво,
   се доказват аналогично. Ще докажем случая с три непразни дървета.

   pure (.) <*> Node f1 l1 r1 <*> Node f2 l2 r2 <*> Node x l3 r3
     = Node (.) (pure (.)) (pure (.)) <*> Node f1 l1 r1 <*> Node f2 l2 r2 <*> Node x l3 r3
     = Node ((.) f1) (pure (.) <*> l1) (pure (.) <*> r1) <*> Node f2 l2 r2 <*> Node x l3 r3
     = Node ((.) f1 f2) (pure (.) <*> l1 <*> l2) (pure (.) <*> r1 <*> r2) <*> Node x l3 r3
     = Node ((f1 . f2) x) (pure (.) <*> l1 <*> l2 <*> l3) (pure (.) <*> r1 <*> r2 <*> r3)
     = Node ((f1 . f2) x) (l1 <*> (l2 <*> l3)) (r1 <*> (r2 <*> r3))
     = Node (f1 (f2 x)) (l1 <*> (l2 <*> l3)) (r1 <*> (r2 <*> r3))
     = Node f1 l1 r1 <*> Node (f2 x) (l2 <*> l3) (r2 <*> r3)
     = Node f1 l1 r1 <*> (Node f2 l2 r2 <*> Node x l3 r3)

3. pure f <*> pure x
     = Node f (pure f) (pure f) <*> Node x (pure x) (pure x)
     = Node (f x) (pure f <*> pure x) (pure f <*> pure x)
     = Node (f x) (pure (f x)) (pure (f x))
     = pure (f x)

4. Empty <*> pure x
     = Empty
     = pure ($ x) <*> Empty
   Node f l r <*> pure x
     = Node f l r <*> Node x (pure x) (pure x)
     = Node (f x) (l <*> pure x) (r <*> pure x)
     = Node (f x) (pure ($ x) <*> l) (pure ($ x) <*> r)
     = Node (($ x) f) (pure ($ x) <*> l) (pure ($ x) <*> r)
     = pure ($ x) <*> Node f l r

Ерго, горната имплементация е валиден апликативен функтор.

-}
