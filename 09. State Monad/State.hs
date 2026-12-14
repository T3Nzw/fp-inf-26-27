module State where

newtype State s a = State {runState :: s -> (a, s)}

instance Functor (State s) where
  fmap f (State sas) = State
    -- sas s :: (a, s)
    $ \s -> let (a, s') = sas s in (f a, s')

instance Applicative (State s) where
  pure a = State $ \s -> (a, s)

  State fs <*> State f = State
    $
    -- fs :: s -> (a -> b, s)
    -- f :: s -> (a, s)
    \s ->
      let (fab, s') = fs s
          (a, s'') = f s'
       in (fab a, s'')

instance Monad (State s) where
  return = pure

  State sas >>= f = State
    $
    -- f :: a -> State s b
    \s ->
      let (a, s') = sas s
          -- sbs :: s -> (b, s)
          State sbs = f a
       in sbs s'

-- put, modify

-- void setName(char const *);
put :: s -> State s ()
put s = modify (const s)

-- put s = State $ \_ -> ((), s)

modify :: (s -> s) -> State s ()
modify f = State $ \s -> ((), f s)

get :: State s s
get = State $ \s -> (s, s)

-- evalState, execState

evalState :: State s a -> s -> a
evalState (State sas) = fst . sas

execState :: State s a -> s -> (a, s)
execState (State sas) = sas
