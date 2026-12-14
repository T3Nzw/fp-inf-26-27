module Turtle where

import State

-- пример за DSL за turtle graphics

type Coord = (Int, Int)

data Turtle = Turtle
  { position :: Coord
  , visited :: [Coord]
  }
  deriving Show

type TurtleGraphics = State Turtle

moveBy :: Coord -> TurtleGraphics ()
moveBy (dx, dy) = do
  Turtle (x, y) visited <- get

  let position' = (x + dx, y + dy)
  let visited' = visited ++ [position']

  put $ Turtle position' visited'

stepNorth, stepSouth, stepEast, stepWest :: Int -> TurtleGraphics ()
stepNorth n = moveBy (0, n)
stepSouth n = moveBy (0, -n)
stepEast n = moveBy (n, 0)
stepWest n = moveBy (-n, 0)

origin :: Coord
origin = (0, 0)

initialTurtle :: Turtle
initialTurtle = Turtle{position = origin, visited = [origin]}

walk :: Int -> TurtleGraphics ()
walk stepSize = do
  stepEast stepSize
  stepWest stepSize
  stepNorth stepSize
  stepSouth stepSize
  stepNorth stepSize
  stepWest stepSize
  stepNorth stepSize
  stepWest stepSize
  stepNorth stepSize
  stepNorth stepSize

walk5 :: Turtle
walk5 = snd $ execState (walk 5) initialTurtle
