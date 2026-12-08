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

{-| Módulo 08: ordenación eficiente sobre listas y arrays inmutables.

Contrato: las cuatro ordenaciones reciben `Maybe (List Int)` y devuelven una
lista nueva. `Nothing` es la secuencia ausente y `Just []` la presente y vacía,
así que se distinguen. Elm no muta, de modo que no hay identidad de contenedor
ni ordenación en sitio que verificar, solo contenido.

Superficie de prueba (Vía B, no es API de dominio): `heapBuild` y `siftDown`
inspeccionan el heap plano sobre `Array`, y `rbEmpty`, `rbInsert`,
`rbToSequence` y `rbSnapshot` el árbol LLRB. `siftDown` valida
`0 <= root < n <= length(arr)` y devuelve `Nothing` si la llamada es inválida,
sin tocar el array.

Coste del heap: `Array` de Elm es un árbol persistente con lecturas y escrituras
`O(log n)`, así que un intercambio cuesta `O(log n)`, un descenso `O(log² n)` y
construir o extraer todo `O(n log² n)`. Es el coste real de la adaptación
persistente; no se le atribuyen las cotas del array mutable de la
especificación.

-}

import Array exposing (Array)


{-| Color del enlace entrante de un nodo del árbol LLRB.
-}
type Color
    = Red
    | Black


{-| Árbol rojo-negro opaco: la suite lo lee por `rbSnapshot`, nunca por sus
constructores.
-}
type RbTree
    = Empty
    | Node Color Int Int RbTree RbTree


{-| Vista de solo lectura del árbol para comprobar sus invariantes.
-}
type RbSnapshot
    = RbNil
    | RbNode Int Int Bool RbSnapshot RbSnapshot


{-| Ordena con el pivote central y partición en tres grupos: los iguales al
pivote no se comparan otra vez, así que una lista con muchas claves repetidas
cuesta `O(n)`.
-}
quickSortImpl : List Int -> List Int
quickSortImpl list =
    case list of
        [] ->
            []

        [ only ] ->
            [ only ]

        _ ->
            case List.drop (List.length list // 2) list |> List.head of
                Nothing ->
                    []

                Just pivot ->
                    let
                        less =
                            List.filter (\x -> x < pivot) list

                        equal =
                            List.filter (\x -> x == pivot) list

                        more =
                            List.filter (\x -> x > pivot) list
                    in
                    quickSortImpl less ++ equal ++ quickSortImpl more


quickSort : Maybe (List Int) -> Maybe (List Int)
quickSort maybeList =
    Maybe.map quickSortImpl maybeList


{-| Mezcla estable: el tramo izquierdo gana los empates.
-}
merge : List Int -> List Int -> List Int
merge left right =
    case ( left, right ) of
        ( [], _ ) ->
            right

        ( _, [] ) ->
            left

        ( hl :: tl, hr :: tr ) ->
            if hl <= hr then
                hl :: merge tl right

            else
                hr :: merge left tr


mergeSortImpl : List Int -> List Int
mergeSortImpl list =
    let
        n =
            List.length list
    in
    if n <= 1 then
        list

    else
        let
            half =
                n // 2
        in
        merge
            (mergeSortImpl (List.take half list))
            (mergeSortImpl (List.drop half list))


mergeSort : Maybe (List Int) -> Maybe (List Int)
mergeSort maybeList =
    Maybe.map mergeSortImpl maybeList


{-| Intercambia dos posiciones del heap plano; `Array.set` cuesta `O(log n)`.
-}
swap : Int -> Int -> Array Int -> Array Int
swap i j arr =
    case ( Array.get i arr, Array.get j arr ) of
        ( Just a, Just b ) ->
            arr |> Array.set i b |> Array.set j a

        _ ->
            arr


valueAt : Array Int -> Int -> Int
valueAt arr index =
    Array.get index arr |> Maybe.withDefault 0


{-| Índice del hijo mayor entre `i` y sus dos hijos dentro de `[0, n)`.
-}
largestChild : Array Int -> Int -> Int -> Int
largestChild arr n i =
    let
        left =
            2 * i + 1

        right =
            left + 1

        largest =
            if left < n && valueAt arr left > valueAt arr i then
                left

            else
                i
    in
    if right < n && valueAt arr right > valueAt arr largest then
        right

    else
        largest


siftDownImpl : Array Int -> Int -> Int -> Array Int
siftDownImpl arr n root =
    let
        largest =
            largestChild arr n root
    in
    if largest == root then
        arr

    else
        siftDownImpl (swap root largest arr) n largest


{-| Restaura la propiedad de max-heap en las `n` primeras posiciones desde
`root`. Devuelve `Nothing` sin tocar el array si la llamada es inválida:
`n < 0`, `n > length(arr)`, `root < 0` o `root >= n`.
-}
siftDown : Array Int -> Int -> Int -> Maybe (Array Int)
siftDown arr n root =
    if n >= 0 && n <= Array.length arr && root >= 0 && root < n then
        Just (siftDownImpl arr n root)

    else
        Nothing


{-| Construye un max-heap bottom-up, de `div(n, 2) - 1` hasta 0. Una secuencia
de longitud menor o igual a 1 ya es un heap válido.
-}
heapBuild : Array Int -> Array Int
heapBuild arr =
    let
        n =
            Array.length arr
    in
    if n <= 1 then
        arr

    else
        List.range 0 (n // 2 - 1)
            |> List.reverse
            |> List.foldl (\i acc -> siftDownImpl acc n i) arr


extractLoop : Array Int -> Int -> Array Int
extractLoop arr n =
    if n <= 1 then
        arr

    else
        let
            swapped =
                swap 0 (n - 1) arr

            next =
                siftDown swapped (n - 1) 0 |> Maybe.withDefault swapped
        in
        extractLoop next (n - 1)


heapSort : Maybe (List Int) -> Maybe (List Int)
heapSort maybeList =
    Maybe.map
        (\list ->
            let
                arr =
                    heapBuild (Array.fromList list)
            in
            Array.toList (extractLoop arr (Array.length arr))
        )
        maybeList


rbEmpty : RbTree
rbEmpty =
    Empty


isRed : RbTree -> Bool
isRed tree =
    case tree of
        Node color _ _ _ _ ->
            color == Red

        Empty ->
            False


opposite : Color -> Color
opposite color =
    if color == Red then
        Black

    else
        Red


{-| Inserción completa: repara el árbol y pinta la raíz de negro.
-}
rbInsert : RbTree -> Int -> RbTree
rbInsert tree value =
    blacken (insert value tree)


blacken : RbTree -> RbTree
blacken tree =
    case tree of
        Node _ key count left right ->
            Node Black key count left right

        Empty ->
            Empty


{-| llrb_rotate_left: child = node.right; node.right = child.left;
child.left = node; child.color = node.color; node.color = Red.
-}
rotateLeft : RbTree -> RbTree
rotateLeft tree =
    case tree of
        Node color key count left (Node _ childKey childCount childLeft childRight) ->
            Node color childKey childCount (Node Red key count left childLeft) childRight

        _ ->
            tree


{-| llrb_rotate_right: espejo de la rotación izquierda.
-}
rotateRight : RbTree -> RbTree
rotateRight tree =
    case tree of
        Node color key count (Node _ childKey childCount childLeft childRight) right ->
            Node color childKey childCount childLeft (Node Red key count childRight right)

        _ ->
            tree


flipOne : RbTree -> RbTree
flipOne tree =
    case tree of
        Node color key count left right ->
            Node (opposite color) key count left right

        Empty ->
            Empty


{-| llrb_flip_colors: el nodo y sus dos hijos alternan color.
-}
flipColors : RbTree -> RbTree
flipColors tree =
    case tree of
        Node color key count left right ->
            Node (opposite color) key count (flipOne left) (flipOne right)

        Empty ->
            Empty


rotateLeftIfNeeded : RbTree -> RbTree
rotateLeftIfNeeded tree =
    case tree of
        Node _ _ _ left right ->
            if isRed right && not (isRed left) then
                rotateLeft tree

            else
                tree

        Empty ->
            Empty


rotateRightIfNeeded : RbTree -> RbTree
rotateRightIfNeeded tree =
    case tree of
        Node _ _ _ left _ ->
            case left of
                Node Red _ _ (Node Red _ _ _ _) _ ->
                    rotateRight tree

                _ ->
                    tree

        Empty ->
            Empty


flipIfNeeded : RbTree -> RbTree
flipIfNeeded tree =
    case tree of
        Node _ _ _ left right ->
            if isRed left && isRed right then
                flipColors tree

            else
                tree

        Empty ->
            Empty


{-| Aplica en orden las tres reglas de LLRB: una rotación puede exponer la
siguiente, así que cada una inspecciona lo que devolvió la anterior. Un
duplicado solo incrementa el contador del nodo correspondiente.
-}
insert : Int -> RbTree -> RbTree
insert value tree =
    let
        grown =
            case tree of
                Empty ->
                    Node Red value 1 Empty Empty

                Node color key count left right ->
                    if value < key then
                        Node color key count (insert value left) right

                    else if value > key then
                        Node color key count left (insert value right)

                    else
                        Node color key (count + 1) left right
    in
    grown
        |> rotateLeftIfNeeded
        |> rotateRightIfNeeded
        |> flipIfNeeded


{-| Emite las claves en orden, cada una repetida `count` veces; `O(n)`.
-}
rbToSequence : RbTree -> List Int
rbToSequence tree =
    emit tree []


emit : RbTree -> List Int -> List Int
emit tree acc =
    case tree of
        Empty ->
            acc

        Node _ key count left right ->
            emit left (List.repeat count key ++ emit right acc)


{-| Vista de solo lectura de la raíz y sus descendientes.
-}
rbSnapshot : RbTree -> RbSnapshot
rbSnapshot tree =
    case tree of
        Empty ->
            RbNil

        Node _ key count left right ->
            RbNode key count (isRed tree) (rbSnapshot left) (rbSnapshot right)


redBlackTreeSort : Maybe (List Int) -> Maybe (List Int)
redBlackTreeSort maybeList =
    Maybe.map
        (\list ->
            rbToSequence
                (List.foldl (\value tree -> rbInsert tree value) rbEmpty list)
        )
        maybeList
