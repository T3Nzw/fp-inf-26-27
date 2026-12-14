module Parser where

import Control.Applicative (Alternative (empty, (<|>)))
import Control.Monad (void)
import Data.Char (isDigit, isLower, isUpper)
import Data.Maybe (fromMaybe)

-- Maybe, Either

newtype ParseError = ParseError {getParseError :: String}
  deriving Show

instance Semigroup ParseError where
  ParseError e1 <> ParseError e2 = ParseError $ e1 <> e2

-- String -> Either ParseError (a, String)

newtype Parser a = Parser {runParser :: String -> Either ParseError (a, String)}

instance Functor Parser where
  fmap f (Parser p) = Parser
    $ \input -> fmap (\(a, input') -> (f a, input')) (p input)

instance Applicative Parser where
  pure a = Parser $ \input -> Right (a, input)

  Parser fp <*> Parser p = Parser
    $ \input -> do
      -- fail-ва директно, ако иамме Left
      (fab, input') <- fp input
      (a, input'') <- p input'
      pure (fab a, input'')

-- Either a b -> (b -> Either a c) -> Either a c

instance Monad Parser where
  return = pure

  Parser p >>= f = Parser
    $ \input -> do
      -- работим с Either монадата в този do-block
      (a, input') <- p input
      let Parser p' = f a
      p' input'

instance Alternative Parser where
  empty = Parser $ \_ -> Left $ ParseError "an error occurred"

  (<|>) = Parser.or

-- item, sat, char, string

-- item "abc" -> Right ('a', "bc")
-- sat isUpper "abc" -> Left ...
-- sat isUpper "Abc" -> Right ('A', "bc")

item :: Parser Char
item = Parser $ \input -> case input of
  [] -> Left $ ParseError "stream is empty"
  h : t -> Right (h, t)

sat :: (Char -> Bool) -> Parser Char
sat p = Parser $ \input -> case input of
  h : t
    | p h -> Right (h, t)
    | otherwise -> Left $ ParseError "character does not satisfy p"
  _ -> Left $ ParseError "stream is empty"

not :: (Char -> Bool) -> Parser Char
not p = sat (Prelude.not . p)

char :: Char -> Parser Char
char c = sat (== c)

notChar :: Char -> Parser Char
notChar c = Parser.not (== c)

string :: String -> Parser String
string "" = epsilon
string (h : t) = liftA2 (:) (char h) (string t)

upper, lower :: Parser Char
upper = sat isUpper
lower = sat isLower

digit :: Parser Int
-- sat isDigit :: Parser Char
-- read . (: [])
digit = (read . pure) <$> sat isDigit

zero :: Parser Int
zero = (read . pure) <$> char '0'

toNumber :: Num a => [a] -> a
toNumber = foldl (\acc x -> acc * 10 + x) 0

-- 0 | (1-9)[0-9]*
number :: Parser Int
number = zero <|> nonzero
 where
  positive = read . pure <$> sat (\c -> isDigit c && c /= '0')
  -- nonzero :: Parser [Int] ~> Parser Int
  nonzero = toNumber <$> liftA2 (:) positive (many digit)

-- парсва числа с плаваща запетая
floating :: Parser Double
floating =
  liftA2 combine wholeParser floatingParser
 where
  wholeParser = fromIntegral <$> number

  combine :: Double -> [Int] -> Double
  combine whole rest =
    let i = length rest
        mul = 10 ^ i
        fl = fromIntegral $ toNumber rest
     in whole + fl / mul

  floatingParser = fromMaybe [] <$> optional (char '.' *> many1 digit)

-- [1,2,3] ~> 123

-- kleene star
-- p* = eps + p+

or :: Parser a -> Parser a -> Parser a
or (Parser p1) (Parser p2) = Parser $ \input ->
  case p1 input of
    Left err1 -> case p2 input of
      Left err2 -> Left $ err1 <> ParseError ", " <> err2
      Right result -> Right result
    Right result -> Right result

-- ""
epsilon :: Parser [a]
epsilon = pure []

many :: Parser a -> Parser [a]
many p = many1 p <|> epsilon

-- p+ = p.p*

-- some, kleene plus
many1 :: Parser a -> Parser [a]
many1 p = do
  x <- p
  xs <- many p
  pure (x : xs)

-- прилага парсера 0 или 1 пъти
optional :: Parser a -> Parser (Maybe a)
optional p = (pure <$> p) <|> pure Nothing

-- чете стойности, разделени от някакъв парсер.
-- например, sepBy (char ' ') digit
-- парсва числа, които са разделени от точно 1 ' '
sepBy :: Parser b -> Parser a -> Parser [a]
sepBy delim p = do
  x <- p
  xs <- many (delim >> p)
  pure (x : xs)

-- прилага първия успешен парсер
choice :: [Parser a] -> Parser a
choice = foldl (<|>) empty

-- void игнорира резултатите на парсера и винаги връща ().
-- дефинирано е за всички монади
whitespace :: Parser ()
-- whitespace = () <$ choice [char ' ', char '\t', char '\n', char '\v', char '\f']
whitespace = void $ choice [char ' ', char '\t', char '\n', char '\v', char '\f']

-- пропуска всички whitespace-ове преди p.
-- можем да дефинираме и парсер, който да
-- чете и тези след p (whitespace *> p <* whitespace),
-- но обикновено винаги се parse-ват leading whitespace-овете.
-- това е, тъй като някои езици са sensitive откъм whitespace-ове
ws :: Parser a -> Parser a
-- ws p = whitespace >> p
ws p = many whitespace *> p

parse :: Parser a -> String -> Either ParseError (a, String)
parse (Parser p) input = p input

-- успява само ако сме прочели всичко от входния поток успешно
eof :: Parser ()
eof = Parser $ \input -> case input of
  [] -> Right ((), "")
  _ -> Left $ ParseError "input not exhausted"

class Parseable a where
  parser :: Parser a

instance Parseable Char where
  parser = item
