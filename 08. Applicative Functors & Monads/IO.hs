module IO where

-- () - unit

-- data () = ()
-- data Void

-- void print();

readThenWrite :: IO ()
readThenWrite = do
  str <- getLine
  putStrLn str

-- syntax sugar for >>=
-- (>>=) :: Monad m => m a -> (a -> m b) -> m b

readThenWrite' :: IO ()
readThenWrite' = getLine >>= putStrLn

readInt :: IO Int
readInt = read <$> getLine

readInts :: Int -> IO ()
readInts 0 = return ()
readInts n = do
  k :: Int <- read <$> getLine
  print k
  readInts (n - 1)

readInts' :: Int -> IO ()
-- IO [Int], f :: [Int] -> [String]
-- map show :: [Int] -> [String]
-- readInts' n = putStrLn $ unwords <$> (map show <$> go n)
-- readInts' n = do
-- ns <- go n
-- mapM_ print ns
readInts' n = go n >>= mapM_ print
 where
  go :: Int -> IO [Int]
  go 0 = return []
  go n = do
    k <- readInt
    (k :) <$> go (n - 1)

-- обещания от часа пример

data StudentValidationError
  = InvalidName
  | InvalidFn
  | InvalidBirthdate
  deriving Show

data Date = Date
  { day :: Int
  , month :: Int
  , year :: Int
  }
  deriving Show

data Student = Student
  { name :: String
  , fn :: String
  , birthdate :: Date
  }
  deriving Show

-- за да не се налага да пишем почти едно и също всеки път
type FieldValidator a = a -> Either StudentValidationError a

validate :: (a -> Bool) -> err -> a -> Either err a
validate p err a
  | p a = Right a
  | otherwise = Left err

validateName :: FieldValidator String
validateName = validate (not . null) InvalidName

validateFn :: FieldValidator String
validateFn = validate (\fn -> not (null fn) && length fn <= 10) InvalidFn

validateBirthdate :: FieldValidator Date
validateBirthdate =
  validate
    ( \(Date day month year) ->
        validDay day && validMonth month && validYear year
    )
    InvalidBirthdate
 where
  validDay d = d > 0
  validMonth m = m > 0 && m <= 12
  validYear y = y >= 0 && y <= 2026

validateStudent :: FieldValidator Student
validateStudent (Student name fn bdate) =
  Student
    <$> validateName name
    <*> validateFn fn
    <*> validateBirthdate bdate
