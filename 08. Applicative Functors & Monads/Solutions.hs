module Solutions where

import Data.Kind (Type)
import Prelude hiding (Applicative (..), Monad (..))

-- (a,c) ~> (b,d)

-- first (+1) (1, "abc") ~> (2, "abc")

class Bifunctor (f :: Type -> Type -> Type) where
  bimap :: (a -> b) -> (c -> d) -> f a c -> f b d
  bimap ab cd = second cd . first ab

  first :: (a -> b) -> f a c -> f b c
  first ab fac = bimap ab id fac

  second :: (c -> d) -> f a c -> f a d
  second cd fac = bimap id cd fac

instance Bifunctor (,) where
  bimap f g (x, y) = (f x, g y)

instance Bifunctor Either where
  bimap f _ (Left x) = Left $ f x
  bimap _ g (Right x) = Right $ g x

add :: (->) Int Int
add = undefined

instance Bifunctor (->) where
  first = undefined
  second = (.)

class Profunctor p where
  dimap :: (b -> a) -> (c -> d) -> p a c -> p b d
  lmap :: (b -> a) -> p a c -> p b c
  rmap :: (c -> d) -> p a c -> p a d

-- <$>

class Functor f => Applicative f where
  pure :: a -> f a

  -- fmap :: (a -> b) -> f a -> f b

  (<*>) :: f (a -> b) -> f a -> f b
  (<*>) fab fa = undefined

  liftA2 :: (a -> b -> c) -> f a -> f b -> f c
  liftA2 abc fa fb = undefined

instance Applicative Maybe where
  pure = Just

  liftA2 op (Just x) (Just y) = Just $ x `op` y
  liftA2 op _ _ = Nothing

  -- apply
  Just f <*> Just x = Just $ f x
  _ <*> _ = Nothing

instance Applicative [] where
  pure x = [x]

  -- (<*>) :: [a -> b] -> [a] -> [b]
  [] <*> _ = []
  -- _ <*> [] = []
  (f : fs) <*> xs = (f <$> xs) <> (fs <*> xs)

-- applicative combines independent values

class Applicative m => Monad m where
  return :: a -> m a
  (>>=) :: m a -> (a -> m b) -> m b

instance Monad Maybe where
  return = pure

  Just x >>= f = f x
  Nothing >>= _ = Nothing

instance Monad [] where
  return = pure

  -- (>>=) :: [a] -> (a -> [b]) -> [b]
  -- [] >>= _ = []
  -- (x:xs) >>= f = f x <> xs >>= f
  (>>=) = flip concatMap
