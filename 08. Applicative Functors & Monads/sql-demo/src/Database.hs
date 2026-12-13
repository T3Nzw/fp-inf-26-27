{-# LANGUAGE OverloadedRecordDot, OverloadedStrings, MultilineStrings, DeriveGeneric, DeriveAnyClass #-}

module Database (seed) where

import Data.Time.Clock
import Database.SQLite.Simple
import Data.Text (Text)
import Database.SQLite.Simple.ToField (ToField(toField))
import Control.Exception (bracket)
import Control.Parallel.Strategies
import GHC.Generics (Generic)

import qualified Data.Text as T

data NewUser = NewUser
  { newUsername :: Text
  , newEmail :: Text
  , newPassword :: Text
  } deriving (Show, Generic, NFData)

data User = User
  { userId :: Int
  , username :: Text
  , email :: Text
  , password :: Text
  } deriving Show

instance ToRow NewUser where
  toRow newUser =
    [ toField newUser.newUsername
    , toField newUser.newEmail
    , toField newUser.newPassword
    ]

instance FromRow User where
  fromRow =
    User
      <$> field
      <*> field
      <*> field
      <*> field

-- queries

createUserTable :: Connection -> IO ()
createUserTable conn = execute_ conn
  """
    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY,
      username TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      password TEXT NOT NULL
    )
  """

cleanTable :: Connection -> IO ()
cleanTable conn = execute_ conn
  "DELETE FROM users"

insertUser :: Connection -> NewUser -> IO ()
insertUser conn = execute conn
  """
    INSERT INTO users (username, email, password)
    VALUES (?,?,?)
    RETURNING id
  """

getAllUsers :: Connection -> IO [User]
getAllUsers conn = query_ conn
  "SELECT * FROM users"

mkMockUser :: Int -> NewUser
mkMockUser i =
  let userI = T.pack $ show i in
    NewUser
      { newUsername = userI
      , newEmail = userI <> "@gmail.com"
      , newPassword = "hashedPassword_" <> userI
      }

mockUsers :: Int -> [NewUser]
mockUsers n = map mkMockUser [1..n]

seed :: IO ()
seed = bracket (open "sql-demo.db") (const (pure ())) $ \conn -> do
  createUserTable conn >> cleanTable conn

  let alex = NewUser "alex" "alex@gmail.com" "password123"
  let bob = NewUser "bob" "bob@gmail.com" "123password"

  insertUser conn alex
  insertUser conn bob

  t0 <- getCurrentTime
  withTransaction conn $ mapM_ (insertUser conn) (mockUsers 10000)
  t1 <- getCurrentTime

  let elapsed = realToFrac (diffUTCTime t1 t0) :: Double

  putStrLn $ "Time elapsed: " <> show elapsed

  -- users <- getAllUsers conn

  -- mapM_ print users

