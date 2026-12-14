module JSON where

import Control.Applicative ((<|>))
import Parser

data JSON
  = Null
  | Boolean Bool
  | Number Double
  | Str String
  | Array [JSON]
  | Object String JSON

instance Show JSON where
  show Null = "null"
  show (Boolean b) = if b then "true" else "false"
  show (Number n) = show n
  show (Str s) = show s
  show (Array values) = show values
  show (Object key value) =
    unwords [show key, ":", show value]

null :: Parser JSON
null = Null <$ string "null"

boolean :: Parser JSON
boolean = (\s -> Boolean $ s == "true") <$> (string "true" <|> string "false")

num :: Parser JSON
num = Number <$> floating

-- за да можем да го преизползваме за str и object
stringParser :: Parser String
stringParser = do
  char '"'
  s <- many $ notChar '"'
  char '"'
  pure s

-- "nfwefjln"
str :: Parser JSON
str = Str <$> stringParser

array :: Parser JSON
array = do
  char '['
  values <- sepBy (ws $ string ",") (ws json)
  ws $ char ']'
  pure $ Array values

object :: Parser JSON
object = do
  char '{'
  key <- ws stringParser
  ws $ char ':'
  value <- ws json
  ws $ char '}'
  pure $ Object key value

json :: Parser JSON
json = ws (object <|> array <|> str <|> num <|> boolean <|> JSON.null)

-- забележка: ако тествате parse json ... в ghci,
-- :l JSON.hs не е достатъчно. зареждат се и двата модула
-- (JSON и Parser), но Parser трябва да се import-не
-- експлицитно, т.е. import Parser

-- 1. :l JSON.hs
-- 2. import Parser
-- 3. parse json "[1,2,3]"

-- без Show инстанцията от по-горе
-- >>> parse (parser :: Parser JSON) "[1,23.4,\"str\",true]"
-- Right (Array [Number 1.0,Number 23.4,Str "str",Boolean True],"")

-- >>> parse (parser :: Parser JSON) "{\"name\":[\"29\",false,[\"Alex\"]]}"
-- Right (Object "name" (Array [Str "29",Boolean False,Array [Str "Alex"]]),"")

-- със Show инстанцията от по-горе
-- >>> parse (parser :: Parser JSON) "        { \"name\" :                       [\"29\" , false ,  [ \"Alex\"]          ]    }      "
-- Right ("name" : ["29",false,["Alex"]],"")

instance Parseable JSON where
  -- не искаме many whitespace или eof да
  -- влизат горе (в json), защото се обръщаме
  -- рекурсивно към него в array и object
  parser = json <* many whitespace <* eof
