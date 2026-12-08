module EfficientSort exposing
    ( RbSnapshot(..)
    , RbTree
    , heapBuild
    , heapSort
    , mergeSort
    , quickSort
    , rbEmpty
    , rbInsert
    , rbSnapshot
    , rbToSequence
    , redBlackTreeSort
    , siftDown
    )

import Array exposing (Array)


type Color
    = Red
    | Black


type RbTree
    = Empty
    | Node Color Int Int RbTree RbTree


type RbSnapshot
    = RbNil
    | RbNode Int Int Bool RbSnapshot RbSnapshot


quickSort : Maybe (List Int) -> Maybe (List Int)
quickSort _ =
    Nothing


mergeSort : Maybe (List Int) -> Maybe (List Int)
mergeSort _ =
    Nothing


heapSort : Maybe (List Int) -> Maybe (List Int)
heapSort _ =
    Nothing


redBlackTreeSort : Maybe (List Int) -> Maybe (List Int)
redBlackTreeSort _ =
    Nothing


heapBuild : Array Int -> Array Int
heapBuild _ =
    Array.empty


siftDown : Array Int -> Int -> Int -> Maybe (Array Int)
siftDown _ _ _ =
    Nothing


rbEmpty : RbTree
rbEmpty =
    Empty


rbInsert : RbTree -> Int -> RbTree
rbInsert _ _ =
    Empty


rbToSequence : RbTree -> List Int
rbToSequence _ =
    []


rbSnapshot : RbTree -> RbSnapshot
rbSnapshot _ =
    RbNil
