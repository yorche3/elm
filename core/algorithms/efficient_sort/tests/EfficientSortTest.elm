module EfficientSortTest exposing (tests)

{-| Pruebas del módulo `efficient_sort` para 08_Efficient_Sort.md: 11 casos de
la tabla por cada uno de los cuatro algoritmos, más heap (Vía B: `heapBuild` y
`siftDown`) y árbol rojo-negro (Vía B: `rbInsert`, `rbToSequence`, `rbSnapshot`).

Adaptaciones: la entrada ausente se representa con `Maybe` (`Nothing`) por
restricción del lenguaje, sin excepciones. Las listas y arrays de Elm son
inmutables, así que no hay identidad ni mutación en sitio que verificar; se
comprueban contenido de entrada y salida. Las invariantes del árbol se
comprueban aquí leyendo el snapshot (clave, contador, rojo, izquierdo, derecho).

-}

import Array exposing (Array)
import EfficientSort
    exposing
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
import Expect exposing (Expectation)
import Test exposing (Test, describe, test)


type alias SortCase =
    { name : String
    , standardInput : List Int
    , standardOutput : List Int
    }


sortCases : List SortCase
sortCases =
    [ SortCase "unordered sequence" [ 12, 11, 13, 5, 6, 7 ] [ 5, 6, 7, 11, 12, 13 ]
    , SortCase "sequence with duplicates" [ 4, 10, 3, 5, 1, 4 ] [ 1, 3, 4, 4, 5, 10 ]
    , SortCase "all equal" [ 5, 5, 5 ] [ 5, 5, 5 ]
    , SortCase "ascending" [ 1, 2, 3, 4, 5 ] [ 1, 2, 3, 4, 5 ]
    , SortCase "reverse-ordered sequence" [ 9, 8, 7, 6, 5, 4 ] [ 4, 5, 6, 7, 8, 9 ]
    , SortCase "odd sized sequence" [ 3, 1, 2 ] [ 1, 2, 3 ]
    , SortCase "even sized sequence" [ 4, 2, 1, 3 ] [ 1, 2, 3, 4 ]
    , SortCase "sequence with negatives" [ 0, -5, 7, -2, 3 ] [ -5, -2, 0, 3, 7 ]
    , SortCase "two elements unordered" [ 2, 1 ] [ 1, 2 ]
    , SortCase "two elements ordered" [ 1, 2 ] [ 1, 2 ]
    , SortCase "two elements equal" [ 1, 1 ] [ 1, 1 ]
    , SortCase "repeated negatives" [ -1, 0, -1 ] [ -1, -1, 0 ]
    , SortCase "single element" [ 1 ] [ 1 ]
    , SortCase "empty" [] []
    ]


sorters : List ( String, Maybe (List Int) -> Maybe (List Int) )
sorters =
    [ ( "quickSort", quickSort )
    , ( "mergeSort", mergeSort )
    , ( "heapSort", heapSort )
    , ( "redBlackTreeSort", redBlackTreeSort )
    ]


sortTests : Test
sortTests =
    describe "Sorting"
        (sorters
            |> List.map
                (\( sorterName, sorter ) ->
                    describe sorterName
                        (List.map
                            (\c ->
                                test c.name <|
                                    \_ ->
                                        sorter (Just c.standardInput)
                                            |> Expect.equal (Just c.standardOutput)
                            )
                            sortCases
                            ++ absentTests sorterName sorter
                        )
                )
        )


absentTests : String -> (Maybe (List Int) -> Maybe (List Int)) -> List Test
absentTests sorterName sorter =
    [ test "absent input" <|
        \_ ->
            sorter Nothing
                |> Expect.equal Nothing
    , test (sorterName ++ " absent is distinct from present empty") <|
        \_ ->
            sorter (Just [])
                |> Expect.notEqual (sorter Nothing)
    , test "absent is distinct from [0]" <|
        \_ ->
            sorter (Just [ 0 ])
                |> Expect.notEqual (sorter Nothing)
    , test "absent is distinct from [-1]" <|
        \_ ->
            sorter (Just [ -1 ])
                |> Expect.notEqual (sorter Nothing)
    ]



-- Heap


heapInputs : List ( String, List Int )
heapInputs =
    [ ( "even size", [ 4, 2, 1, 3, 9, 7 ] )
    , ( "odd size", [ 12, 11, 13, 5, 6, 7, 1 ] )
    , ( "duplicates and negatives", [ 0, -5, 7, -2, 3, -5, 7 ] )
    , ( "two elements", [ 1, 2 ] )
    ]


isMaxHeap : Int -> Array Int -> Bool
isMaxHeap n arr =
    List.range 1 (n - 1)
        |> List.all
            (\i ->
                case ( Array.get ((i - 1) // 2) arr, Array.get i arr ) of
                    ( Just parent, Just child ) ->
                        parent >= child

                    _ ->
                        False
            )


swap : Int -> Int -> Array Int -> Array Int
swap i j arr =
    case ( Array.get i arr, Array.get j arr ) of
        ( Just a, Just b ) ->
            arr |> Array.set i b |> Array.set j a

        _ ->
            arr


isSortedList : List Int -> Bool
isSortedList xs =
    List.map2 (<=) xs (List.drop 1 xs) |> List.all identity


{-| Heap activo `[0, n)` con propiedad padre >= hijos, sufijo ordenado y
prefijo <= sufijo.
-}
heapStateOk : Int -> Array Int -> Bool
heapStateOk n arr =
    let
        suffix =
            Array.toList (Array.slice n (Array.length arr) arr)

        prefix =
            Array.toList (Array.slice 0 n arr)
    in
    isMaxHeap n arr
        && isSortedList suffix
        && (case ( List.maximum prefix, List.head suffix ) of
                ( Just m, Just s ) ->
                    m <= s

                _ ->
                    True
           )


extractAll : Int -> Array Int -> List Bool
extractAll n arr =
    if n <= 1 then
        []

    else
        let
            swapped =
                swap 0 (n - 1) arr

            next =
                Maybe.withDefault swapped (siftDown swapped (n - 1) 0)
        in
        heapStateOk (n - 1) next :: extractAll (n - 1) next


heapTests : Test
heapTests =
    describe "Heap"
        (List.concatMap
            (\( name, input ) ->
                let
                    arr =
                        Array.fromList input

                    built =
                        heapBuild arr
                in
                [ test (name ++ ": heapBuild keeps a max-heap with the same elements") <|
                    \_ ->
                        Expect.all
                            [ \_ -> isMaxHeap (Array.length built) built |> Expect.equal True
                            , \_ -> List.sort (Array.toList built) |> Expect.equal (List.sort input)
                            ]
                            ()
                , test (name ++ ": invariants hold after each extraction") <|
                    \_ ->
                        extractAll (Array.length built) built
                            |> List.all identity
                            |> Expect.equal True
                ]
            )
            heapInputs
            ++ [ test "siftDown rejects negative root" <|
                    \_ ->
                        siftDown (Array.fromList [ 3, 1, 2 ]) 3 -1
                            |> Expect.equal Nothing
               , test "siftDown rejects n larger than size" <|
                    \_ ->
                        siftDown (Array.fromList [ 3, 1, 2 ]) 4 0
                            |> Expect.equal Nothing
               , test "siftDown rejects root >= n" <|
                    \_ ->
                        siftDown (Array.fromList [ 3, 1, 2 ]) 2 2
                            |> Expect.equal Nothing
               , test "siftDown restores heap when children are heaps" <|
                    \_ ->
                        siftDown (Array.fromList [ 1, 9, 8, 5, 4, 3 ]) 6 0
                            |> Maybe.map (isMaxHeap 6)
                            |> Expect.equal (Just True)
               ]
        )



-- Red-black tree


type alias TreeCase =
    { name : String
    , standardInput : List Int
    }


treeCases : List TreeCase
treeCases =
    [ TreeCase "left rotation" [ 1, 2 ]
    , TreeCase "right rotation and colors" [ 3, 2, 1 ]
    , TreeCase "combined rotations" [ 3, 1, 2 ]
    , TreeCase "propagation" [ 1, 2, 3, 4, 5, 6, 7 ]
    , TreeCase "propagation reversed" [ 7, 6, 5, 4, 3, 2, 1 ]
    , TreeCase "counts" [ 2, 2, 1, 3, 2 ]
    ]


{-| Devuelve (altura negra, suma de contadores) si el subárbol es válido:
orden ABB con límites de ancestros, sin rojo-rojo, sin enlace rojo derecho,
contadores positivos e igual altura negra.
-}
checkNode : Maybe Int -> Maybe Int -> Bool -> RbSnapshot -> Maybe ( Int, Int )
checkNode lo hi parentRed snap =
    case snap of
        RbNil ->
            Just ( 1, 0 )

        RbNode key count isRed left right ->
            let
                inBounds =
                    (Maybe.map (\l -> key > l) lo |> Maybe.withDefault True)
                        && (Maybe.map (\h -> key < h) hi |> Maybe.withDefault True)

                isRedNode s =
                    case s of
                        RbNode _ _ r _ _ ->
                            r

                        RbNil ->
                            False
            in
            if not inBounds || count <= 0 || (parentRed && isRed) || isRedNode right then
                Nothing

            else
                Maybe.map2
                    (\( hl, cl ) ( hr, cr ) ->
                        if hl == hr then
                            Just ( hl + (if isRed then 0 else 1), cl + cr + count )

                        else
                            Nothing
                    )
                    (checkNode lo (Just key) isRed left)
                    (checkNode (Just key) hi isRed right)
                    |> Maybe.andThen identity


treeValid : Int -> RbTree -> Bool
treeValid inserted tree =
    case rbSnapshot tree of
        RbNil ->
            inserted == 0

        (RbNode _ _ isRed _ _) as root ->
            not isRed
                && (checkNode Nothing Nothing False root
                        |> Maybe.map (\( _, total ) -> total == inserted)
                        |> Maybe.withDefault False
                   )


insertChecking : List Int -> ( RbTree, List Bool, Int )
insertChecking values =
    List.foldl
        (\v ( tree, oks, n ) ->
            let
                next =
                    rbInsert tree v
            in
            ( next, oks ++ [ treeValid (n + 1) next ], n + 1 )
        )
        ( rbEmpty, [], 0 )
        values


treeTests : Test
treeTests =
    describe "Red-black tree"
        (test "empty tree is valid and emits empty sequence" (\_ ->
            Expect.all
                [ \_ -> treeValid 0 rbEmpty |> Expect.equal True
                , \_ -> rbToSequence rbEmpty |> Expect.equal []
                ]
                ()
         )
            :: List.concatMap
                (\c ->
                    let
                        ( tree, oks, _ ) =
                            insertChecking c.standardInput
                    in
                    [ test (c.name ++ ": invariants hold after each insertion") <|
                        \_ -> Expect.equal (List.map (\_ -> True) c.standardInput) oks
                    , test (c.name ++ ": in-order emission is sorted with frequencies") <|
                        \_ -> Expect.equal (List.sort c.standardInput) (rbToSequence tree)
                    ]
                )
                treeCases
        )


tests : Test
tests =
    describe "Testing EfficientSort"
        [ sortTests
        , heapTests
        , treeTests
        ]
