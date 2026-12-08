# Efficient Sort — Elm

Implementación de la especificación [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort) en **Elm**, con un enfoque manual y minimalista.

**ES:** Cuatro ordenamientos sobre secuencias inmutables (`quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort`) más la superficie mínima de inspección del heap plano y del árbol LLRB. Se ejecuta con `elm-test` (`elm-explorations/test`); el gestor de dependencias es el propio de Elm (`elm.json`).

**EN:** Four sorts over immutable sequences (`quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort`) plus the minimal inspection surface of the flat heap and the LLRB tree. Run with `elm-test` (`elm-explorations/test`); dependency management is Elm's own (`elm.json`).

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| [`src/EfficientSort.elm`](src/EfficientSort.elm) | Los cuatro ordenamientos, el heap plano sobre `Array` y el árbol LLRB con contadores / The four sorts, the flat heap over `Array`, and the counted LLRB tree |
| [`tests/EfficientSortTest.elm`](tests/EfficientSortTest.elm) | Suite de `elm-test`: 97 pruebas en tres grupos (`Sorting`, `Heap`, `Red-black tree`) / `elm-test` suite: 97 tests in three groups |
| [`elm.json`](elm.json) | Manifiesto de aplicación; `elm-explorations/test` en `test-dependencies` / Application manifest; `elm-explorations/test` under `test-dependencies` |
| [`.gitignore`](.gitignore) | Excluye `elm-stuff/` y `repl-temp-*` / Ignores `elm-stuff/` and `repl-temp-*` |
| `elm-stuff/` | Caché de compilación generada, no versionada / Generated build cache, not versioned |

**ES:** el módulo vive en `src/` y la suite en `tests/EfficientSortTest.elm`. Elm descubre `tests/**/*.elm` y **`elm-test` es el runner**, así que no existen `test/run_tests.ext` ni un fichero de casos aparte.

**EN:** the module lives under `src/` and the suite under `tests/EfficientSortTest.elm`. Elm discovers `tests/**/*.elm` and **`elm-test` is the runner**, so neither `test/run_tests.ext` nor a separate cases file exists.

**Nota de desviación / Deviation note:**

**ES:** la especificación espera `src/efficient_sort.ext`, `test/efficient_sort_test.ext` y `test/run_tests.ext`. Aquí `src/` coincide, pero el fichero de módulo toma el nombre del módulo (`EfficientSort.elm`), la carpeta de pruebas es `tests/` en plural y el runner es `elm-test`; la especificación permite el layout propio del lenguaje si se declara.

**EN:** the specification expects `src/efficient_sort.ext`, `test/efficient_sort_test.ext`, and `test/run_tests.ext`. Here `src/` matches, but the module file takes the module name (`EfficientSort.elm`), the test folder is `tests/` in the plural, and the runner is `elm-test`; the specification allows the language's own layout when declared.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** el proyecto se creó con `elm init` y se completó a mano. Elm no tiene mutación ni `null`: las entradas ausentes son `Maybe`, los fallos son valores (`Nothing`) y la reparación del árbol se expresa reconstruyendo nodos, no escribiendo enlaces.

**EN:** the project was created with `elm init` and completed by hand. Elm has no mutation and no `null`: absent inputs are `Maybe`, failures are values (`Nothing`), and tree repair is expressed by rebuilding nodes rather than writing links.

```bash
printf 'y\n' | elm init
```

---

## 📄 Configuración clave / Key Configuration

- `elm.json`: aplicación con `src` como único `source-directories` y Elm `0.19.1`; dependencias directas `elm/core`, `elm/browser` y `elm/html`, de donde procede `Array` / application with `src` as the only `source-directories` and Elm `0.19.1`; direct dependencies `elm/core`, `elm/browser`, and `elm/html`, which provides `Array`.
- `test-dependencies`: `elm-explorations/test` `2.2.1`, con `elm/bytes` y `elm/random` como indirectas; es lo que permite a `elm-test` arrancar / `elm-explorations/test` `2.2.1`, with `elm/bytes` and `elm/random` indirect; this is what allows `elm-test` to start.
- Sin dependencias externas de ordenación ni de árboles: el heap y el LLRB son código propio / No external sorting or tree dependencies: the heap and LLRB are own code.

---

## 🚀 Compilación y ejecución / Build & Run

```bash
elm make src/EfficientSort.elm --output=/dev/null   # comprobación de tipos / type check
elm-test
```

**Salida real / Actual output:**

```text
$ elm make src/EfficientSort.elm --output=/dev/null
Compiling ...
Success!

$ elm-test
CompilingCompiling > Starting tests

elm-test 0.19.1-revision17
--------------------------

Running 97 tests. To reproduce these results, run: elm-test --fuzz 100 --seed 253258145763049


TEST RUN PASSED

Duration: 96 ms
Passed:   97
Failed:   0
```

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quickSort` | `Maybe (List Int) → Maybe (List Int)` | `O(n log n)` promedio; `O(n²)` peor; `O(n)` todo igual | Partición en tres grupos con pivote del índice central; nueva lista, no ordena en sitio / three-way partition around the middle-index pivot; new list, not in-place |
| `mergeSort` | `Maybe (List Int) → Maybe (List Int)` | `O(n log n)` siempre | Top-down, fusión estable que prefiere la izquierda; nueva lista / top-down, stable merge preferring the left; new list |
| `heapSort` | `Maybe (List Int) → Maybe (List Int)` | `O(n log² n)` | `Array` persistente: cada lectura/escritura cuesta `O(log n)`; nueva lista / persistent `Array`: every read/write costs `O(log n)`; new list |
| `redBlackTreeSort` | `Maybe (List Int) → Maybe (List Int)` | `O(n log d)` inserción, `O(n)` emisión | LLRB 2-3 persistente con contador por clave / persistent 2-3 LLRB with a per-key count |
| `heapBuild` | `Array Int → Array Int` | `O(n log² n)` | Superficie de prueba: construcción bottom-up sobre `[0, n)` / test surface: bottom-up build over `[0, n)` |
| `siftDown` | `Array Int → Int → Int → Maybe (Array Int)` | `O(log² n)` | Superficie de prueba: valida límites antes de tocar el array / test surface: validates bounds before touching the array |
| `rbEmpty`, `rbInsert`, `rbToSequence` | `RbTree` / `RbTree → Int → RbTree` / `RbTree → List Int` | `O(1)` / `O(log d)` / `O(n)` | Superficie de prueba: árbol opaco, inserción completa y emisión in-order / test surface: opaque tree, completed insertion, in-order emission |
| `rbSnapshot` | `RbTree → RbSnapshot` | `O(d)` | Superficie de prueba: vista de solo lectura con clave, contador, color e hijos / test surface: read-only view with key, count, colour, and children |

### Quick Sort: separar antes de ordenar / Separate before sorting

**ES:** La idea es elegir un valor ya presente y repartir el resto en tres grupos: menores, iguales y mayores. La invariante es que los tres grupos no solapan en valor, así que concatenar «menores ordenados, iguales, mayores ordenados» produce una secuencia ordenada sin comparar de nuevo. Los iguales no se recursan: por eso una entrada como `[5, 5, 5]` termina tras una sola partición lineal. Cada llamada reduce el tamaño de los subproblemas, de modo que la recursión termina en listas de longitud 0 o 1. El pivote se toma con `List.drop (length // 2) |> List.head`, es decir, el elemento del índice central, y se vuelve a elegir en cada subproblema.

**EN:** The idea is to pick a value already present and split the rest into less, equal, and greater. The invariant is that the three groups do not overlap in value, so concatenating "sorted less, equal, sorted greater" yields a sorted sequence with no new comparisons. Equal values are not recursed: an input such as `[5, 5, 5]` therefore ends after one linear partition. Each call shrinks its subproblems, so recursion terminates on lists of length 0 or 1. The pivot comes from `List.drop (length // 2) |> List.head`, the middle index, and is chosen again for every subproblem.

**Ejemplo razonado / Worked example:** `[12, 11, 13, 5, 6, 7]` tiene pivote en el índice 3, `5`; quedan `less = []`, `equal = [5]`, `more = [12, 11, 13, 6, 7]`. En `more` el pivote es `13`, con `less = [12, 11, 6, 7]` y `more = []`; ese `less` toma pivote `6` y produce `[6]` y `[12, 11, 7]`; este último toma pivote `11` y queda `[7, 11, 12]`. La concatenación final es `[5, 6, 7, 11, 12, 13]`.

**Coste real y propiedad / Actual cost and ownership:** particionar cuesta `O(n)` por llamada y `++` copia el lado izquierdo; con partes equilibradas el total es `O(n log n)`, pero un pivote central determinista admite `O(n²)`. La pila no hereda la cota `O(log n)` del buffer: hay dos llamadas recursivas y no se itera sobre la partición mayor, así que el peor caso es `O(n)` de pila; la guía por familias lo advierte expresamente para listas persistentes. La salida es una lista nueva y la entrada no se modifica.

**EN:** partitioning costs `O(n)` per call and `++` copies the left side; balanced parts total `O(n log n)`, but a deterministic middle pivot still admits `O(n²)`. The stack does not inherit the mutable buffer's `O(log n)` bound: there are two recursive calls and no iteration over the larger partition, so the worst case is `O(n)` stack; the family guide states this explicitly for persistent lists. The output is a new list and the input is not modified.

### Merge Sort: ordenar antes de unir / Sort before joining

**ES:** La idea es dividir la lista por la mitad, ordenar cada mitad y fusionarlas. La invariante de `merge` es que ambas entradas ya están ordenadas y que la salida conserva esa condición al emitir siempre la cabeza menor. El caso base es una lista de longitud 0 o 1, ya ordenada; cada nivel reduce el tamaño a la mitad, así que la recursión termina en `O(log n)` niveles. En los empates gana la izquierda (`hl <= hr`), lo que hace la fusión **estable**: el orden relativo de valores iguales se conserva.

**EN:** The idea is to halve the list, sort each half, and merge them. `merge`'s invariant is that both inputs are already sorted and the output preserves that by always emitting the smaller head. The base case is a list of length 0 or 1, already sorted; each level halves the size, so recursion ends after `O(log n)` levels. Ties go to the left (`hl <= hr`), making the merge **stable**: the relative order of equal values is preserved.

**Ejemplo razonado / Worked example:** `[4, 2, 1, 3]` se divide en `[4, 2]` y `[1, 3]`; cada mitad en singletons `[4]`, `[2]`, `[1]`, `[3]`; las fusiones producen `[2, 4]` y `[1, 3]`, y la fusión final compara cabezas: `1`, luego `2`, luego `3`, luego `4`.

**Coste real y propiedad / Actual cost and ownership:** `List.take` y `List.drop` cuestan `O(k)` y el reparto se repite en cada nivel, así que el total es `O(n log n)`; el espacio auxiliar es `O(n)` para la salida. `merge` no es de cola en ambas ramas (construye la lista al volver), por lo que la pila es `O(log n)` en profundidad más el trabajo pendiente. Devuelve una lista nueva y no altera la entrada.

**EN:** `List.take` and `List.drop` cost `O(k)` and the split repeats at every level, so the total is `O(n log n)`; auxiliary space is `O(n)` for the output. `merge` is not tail-recursive on both branches (it builds the list on return), so the stack is `O(log n)` deep plus pending work. It returns a new list and leaves the input unchanged.

### Heap Sort: conservar solo el orden necesario / Retain only the needed order

**ES:** Un max-heap es una secuencia plana donde cada padre es mayor o igual que sus hijos; el mayor vive en el índice 0. `heapBuild` construye esa propiedad de abajo arriba recorriendo de `n // 2 - 1` a 0, porque los índices posteriores son hojas y ya son heaps válidos. `extractLoop` intercambia la raíz con el último elemento activo y reduce el heap activo en uno, dejando un sufijo ordenado. La invariante comprobada por la suite es la conjunción de tres hechos: el prefijo `[0, n)` es max-heap, el sufijo `[n, length)` está ordenado y todo valor del prefijo es menor o igual que el primero del sufijo. La terminación sale de que `siftDownImpl` desciende por índices estrictamente crecientes y de que `n` decrece en cada extracción.

**EN:** A max-heap is a flat sequence where every parent is greater than or equal to its children; the maximum sits at index 0. `heapBuild` establishes that property bottom-up from `n // 2 - 1` down to 0, because later indices are leaves and already valid heaps. `extractLoop` swaps the root with the last active element and shrinks the active heap by one, leaving a sorted suffix. The invariant the suite checks is the conjunction of three facts: prefix `[0, n)` is a max-heap, suffix `[n, length)` is sorted, and every prefix value is less than or equal to the first suffix value. Termination follows because `siftDownImpl` descends through strictly increasing indices and `n` decreases on every extraction.

**Ejemplo razonado / Worked example:** con `[4, 2, 1, 3, 9, 7]`, `heapBuild` empieza en el índice `2` (`1` frente al hijo `7`) y lo sube; sigue en el índice `1` (`2` frente a `9`) y finalmente en el 0 (`4` frente a `9`). El heap queda `[9, 4, 7, 3, 2, 1]`. La primera extracción intercambia `9` y `1` y desciende `1` hasta `[7, 4, 1, 3, 2 | 9]`, con el sufijo ya ordenado.

**Coste real y propiedad / Actual cost and ownership:** `Array` de Elm es un árbol persistente, no un buffer mutable: `Array.get` y `Array.set` cuestan `O(log n)`. Por eso un intercambio cuesta `O(log n)`, un descenso `O(log² n)`, y tanto construir como extraer todo cuestan `O(n log² n)`. Es el coste de la adaptación persistente y no se le atribuyen las cotas `O(n)` / `O(n log n)` del array mutable. La entrada `List` no se toca y la salida es una lista nueva.

**EN:** Elm's `Array` is a persistent tree, not a mutable buffer: `Array.get` and `Array.set` cost `O(log n)`. A swap therefore costs `O(log n)`, a descent `O(log² n)`, and both building and extracting everything cost `O(n log² n)`. This is the persistent adaptation's cost and it does not claim the mutable array's `O(n)` / `O(n log n)` bounds. The input `List` is untouched and the output is a new list.

### Red-black tree: ordenar enlaces / Ordering links

**ES:** El árbol es un LLRB 2-3: el color de cada nodo describe el enlace que lo une a su padre y cada clave distinta crea un nodo con `key`, `count`, `color`, `left` y `right`. La inserción desciende por comparación, incrementa `count` en los duplicados y, al volver, aplica en orden las tres reparaciones: rotar a la izquierda si hay enlace rojo derecho sin izquierdo rojo, rotar a la derecha si hay dos rojos izquierdos seguidos, y alternar colores si ambos hijos son rojos. `rbInsert` cierra pintando la raíz de negro. Las invariantes son orden ABB con límites de ancestros, raíz negra, ausencia de rojo-rojo, ausencia de enlace rojo derecho e igual altura negra. La terminación sale de que la recursión desciende un nivel por comparación y las reparaciones son transformaciones locales finitas. La emisión es in-order y repite cada clave `count` veces.

**EN:** The tree is a 2-3 LLRB: each node's colour describes the link to its parent, and every distinct key creates a node with `key`, `count`, `color`, `left`, and `right`. Insertion descends by comparison, increments `count` on duplicates, and on the way back applies the three repairs in order: rotate left on a right red link without a left red, rotate right on two consecutive left reds, and flip colours when both children are red. `rbInsert` closes by blackening the root. The invariants are BST order with ancestor bounds, black root, no red-red link, no right-leaning red link, and equal black height. Termination follows because recursion descends one level per comparison and repairs are finite local transforms. Emission is in-order and repeats each key `count` times.

**Ejemplo razonado / Worked example:** insertar `[1, 2]` crea la raíz roja `1`, coloca `2` a la derecha y la regla izquierda la convierte en `2` negra con hijo izquierdo `1` rojo. Insertar después `3` en `[3, 2, 1]` produce dos rojos izquierdos encadenados y la rotación derecha deja la raíz `2` negra con hijos `1` y `3`; un duplicado como el segundo `2` de `[2, 2, 1, 3, 2]` solo incrementa su contador a `3` y la emisión lo repite tres veces.

**Coste real y propiedad / Actual cost and ownership:** cada inserción reconstruye `O(log(d + 1))` nodos sin copiar subárboles, así que ordenar cuesta `O(n log d)`; la emisión es lineal porque `List.repeat` y las concatenaciones suman `O(n)` en total. La memoria es `O(d)` nodos más la salida, y la pila es `O(log d)` por inserción y por emisión. El árbol es un valor nuevo; la entrada no cambia.

**EN:** every insertion rebuilds `O(log(d + 1))` nodes without copying subtrees, so sorting costs `O(n log d)`; emission is linear because `List.repeat` and the concatenations total `O(n)`. Memory is `O(d)` nodes plus the output, and the stack is `O(log d)` per insertion and per emission. The tree is a new value; the input does not change.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Un único módulo `EfficientSort` con los cuatro ordenamientos y las ayudas de inspección | Un módulo por algoritmo | Los cuatro comparten el contrato `Maybe (List Int)` y el dominio; el README y la suite los agrupan por operación sin duplicar tipos / all four share the `Maybe (List Int)` contract and domain; the README and suite group them by operation without duplicating types |
| Partición en tres grupos sobre listas | Hoare o Lomuto con índices y buffer mutable | Elm no muta: sobre una lista solo hay cabeza y cola, y el grupo de iguales evita reordenar duplicados / Elm does not mutate: a list only offers head and tail, and the equal group avoids re-sorting duplicates |
| Heap plano sobre `Array` persistente | Montículo enlazado o reconstrucción de la lista | Conserva la forma teórica del heap plano con índices de hijos y un coste de actualización `O(log n)` declarado / keeps the flat heap's theoretical shape with child indices and a declared `O(log n)` update cost |
| LLRB persistente con contador | Okasaki o rojo-negro convencional | LLRB es la base de la especificación y el contador preserva duplicados sin nodos repetidos / LLRB is the specification's baseline and the counter preserves duplicates without repeated nodes |
| Tres grupos de pruebas en una sola suite | Tres ficheros separados | `elm-test` ejecuta todos los módulos de `tests/`; la separación lógica no exige separación física / `elm-test` runs every module under `tests/`; logical separation does not require physical separation |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `absent` como entrada y salida | `Maybe (List Int)`: `Nothing` es ausencia y `Just []` la secuencia vacía presente | Elm no tiene `null` ni excepciones; la especificación autoriza `Option`/`Maybe` cuando el lenguaje lo exige para distinguir la ausencia / Elm has no `null` or exceptions; the specification allows `Option`/`Maybe` when the language needs it to distinguish absence |
| Quick y heap **in-place** con `swap` | Devuelven listas nuevas | Las listas y arrays de Elm son inmutables; no hay identidad de contenedor que conservar / Elm's lists and arrays are immutable; there is no container identity to preserve |
| Hoare con índices `[low, high]` y recursión sobre la partición menor | Partición en tres grupos con pivote del índice central y dos llamadas recursivas | Las listas persistentes no ofrecen acceso indexado constante; la guía por familias presenta este esquema y advierte que no hereda la pila `O(log n)` / persistent lists offer no constant-time indexing; the family guide presents this scheme and warns it does not inherit the `O(log n)` stack |
| Heap plano con acceso y escritura `O(1)` | `Array` persistente con `get`/`set` en `O(log n)` | Es el almacenamiento plano que Elm ofrece; el coste real `O(n log² n)` queda declarado / it is the flat storage Elm offers; the actual `O(n log² n)` cost is declared |
| `append_in_order` con `append` amortizado | `List.repeat count key ++ emit right acc` | La concatenación copia solo el bloque de la clave, así que la emisión total sigue siendo `O(n)` / concatenation copies only the key's block, so total emission stays `O(n)` |
| Helpers privados de heap y árbol | Superficie de prueba Vía B: `heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`, `rbToSequence`, `rbSnapshot`, `RbSnapshot(..)` | La suite vive en otro módulo y no ve los constructores de `RbTree`; la especificación exige la inspección de invariantes y la autoriza como superficie de prueba / the suite lives in another module and cannot see `RbTree`'s constructors; the specification requires invariant inspection and authorises it as a test surface |
| `sift_down(arr, n, root)` con precondiciones implícitas | `siftDown` valida `0 <= root < n <= length(arr)` y devuelve `Nothing` si la llamada es inválida | Una llamada pública inválida debe devolver `absent`, no ocultarse como éxito / an invalid public call must return `absent`, not hide as success |
| `quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort` (`snake_case`) | `quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort` (`camelCase`) | Convención de nombres de Elm / Elm naming convention |
| `src/efficient_sort.ext`, `test/efficient_sort_test.ext`, `test/run_tests.ext` | `src/EfficientSort.elm`, `tests/EfficientSortTest.elm`; `elm-test` es el runner | Convención de Elm: el fichero toma el nombre del módulo y `elm-test` descubre la carpeta `tests/` / Elm convention: the file takes the module name and `elm-test` discovers the `tests/` folder |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort` | Entrada ausente / absent input | `Nothing` | `quickSort Nothing` → `Nothing` |
| `quickSort`, `mergeSort`, `heapSort`, `redBlackTreeSort` | Entrada vacía presente / present empty input | No es fallo: `Just []` | `mergeSort (Just [])` → `Just []` |
| `siftDown` | `root < 0`, `root >= n`, `n < 0` o `n > length(arr)` | `Nothing`, sin tocar el array / without touching the array | `siftDown (Array.fromList [ 3, 1, 2 ]) 3 -1` → `Nothing` |
| Rotaciones y cambios de color LLRB | Precondiciones incumplidas / unmet preconditions | No representable: son privadas y solo se llaman desde `insert` / private and only called from `insert` | — |
| Entrada nula / null input | El tipo es `Maybe (List Int)` / the type is `Maybe (List Int)` | No aplica / Not applicable | La ausencia se representa con `Nothing`, no con `null` / absence is `Nothing`, not `null` |

---

## ✅ Cobertura de pruebas / Test coverage

**ES:** El mapa es `unidad/variante → casos aplicables → grupo lógico → fichero/suite → runner`: los cuatro ordenamientos comparten los mismos casos de la tabla, el heap y el árbol tienen sus propios escenarios de invariante, y todo vive en `tests/EfficientSortTest.elm` ejecutado por `elm-test`.

**EN:** The map is `unit/variant → applicable cases → logical group → file/suite → runner`: the four sorts share the same table cases, the heap and tree have their own invariant scenarios, and everything lives in `tests/EfficientSortTest.elm` run by `elm-test`.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `Sorting > {sorter} > unordered sequence` | Los cuatro ordenamientos / all four sorts |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | `Sorting > {sorter} > sequence with duplicates` | Multiplicidad conservada / multiplicity preserved |
| Todos iguales / All equal | Sí / Yes | `Sorting > {sorter} > all equal` | Quick termina tras una partición / quick ends after one partition |
| Ascendente / Ascending | Sí / Yes | `Sorting > {sorter} > ascending` | |
| Secuencia ordenada inversamente / Reverse-ordered | Sí / Yes | `Sorting > {sorter} > reverse-ordered sequence` | |
| Tamaño impar y par / Odd and even sized | Sí / Yes | `Sorting > {sorter} > odd sized sequence`, `even sized sequence` | Dos pruebas por ordenamiento / two tests per sort |
| Secuencia con negativos / Sequence with negatives | Sí / Yes | `Sorting > {sorter} > sequence with negatives` | Enteros negativos y cero / negative integers and zero |
| Dos elementos / Two elements | Sí / Yes | `Sorting > {sorter} > two elements unordered`, `two elements ordered`, `two elements equal` | Tres pruebas por ordenamiento / three tests per sort |
| Negativos repetidos / Repeated negatives | Sí / Yes | `Sorting > {sorter} > repeated negatives` | |
| Un solo elemento y vacía / Single element and empty | Sí / Yes | `Sorting > {sorter} > single element`, `empty` | |
| Entrada ausente / Absent input | Sí / Yes | `Sorting > {sorter} > absent input`, `absent is distinct from present empty`, `absent is distinct from [0]`, `absent is distinct from [-1]` | Cuatro pruebas por ordenamiento / four tests per sort |
| Heap: propiedad e invariantes tras construir y cada extracción / Heap: property and invariants after build and each extraction | Sí / Yes | `Heap > {even size, odd size, duplicates and negatives, two elements} > heapBuild keeps a max-heap…`, `invariants hold after each extraction` | Tamaños pares e impares, sufijo ordenado y prefijo <= sufijo / even and odd sizes, sorted suffix and prefix <= suffix |
| Heap: límites de `siftDown` y restauración / `siftDown` bounds and restoration | Sí / Yes | `Heap > siftDown rejects negative root`, `rejects n larger than size`, `rejects root >= n`, `restores heap when children are heaps` | |
| Árbol: invariantes tras cada inserción completa / Tree: invariants after each completed insertion | Sí / Yes | `Red-black tree > {left rotation, right rotation and colors, combined rotations, propagation, propagation reversed, counts} > invariants hold after each insertion` | Orden ABB, raíz negra, rojo-rojo, altura negra, contadores y enlace rojo derecho / BST order, black root, red-red, black height, counts, right red link |
| Árbol: emisión in-order y árbol vacío / Tree: in-order emission and empty tree | Sí / Yes | `Red-black tree > empty tree is valid and emits empty sequence`, `in-order emission is sorted with frequencies` | |

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| `quickSort` no itera sobre la partición mayor: dos llamadas recursivas / `quickSort` does not iterate over the larger partition | Pila `O(n)` en el peor caso, frente a la `O(log n)` de la referencia mutable / `O(n)` worst-case stack instead of the mutable reference's `O(log n)` | Declarado en _Adaptaciones idiomáticas_. Una pila explícita de tareas acotaría la profundidad si se necesitara / declared above; an explicit task stack would bound depth if needed |
| `heapSort` sobre `Array` persistente / `heapSort` over a persistent `Array` | `O(n log² n)` en lugar de `O(n log n)`: `get`/`set` cuestan `O(log n)` / `O(n log² n)` instead of `O(n log n)`: `get`/`set` cost `O(log n)` | Es el coste real del almacenamiento plano disponible en Elm; se declara y no se atribuyen cotas del array mutable / it is the real cost of Elm's flat storage; declared, with no mutable-array bounds claimed |
| `merge` y `emit` no son de cola en todas las ramas / not tail-recursive on all branches | La pila crece con la profundidad `O(log n)` del árbol o la lista / stack grows with the `O(log n)` depth | La especificación no fija cota de pila; un acumulador con inversión final sería la alternativa / the specification sets no stack bound; an accumulator with a final reverse is the alternative |

---

## 📝 Notas de implementación / Implementation Notes

- **ES:** Elm no tiene excepciones: el fallo es un valor. `Maybe` envuelve la secuencia porque la especificación exige distinguir `absent` de `[]`, `[0]` y `[-1]`, y la suite lo prueba con cuatro casos por ordenamiento. **EN:** Elm has no exceptions: failure is a value. `Maybe` wraps the sequence because the specification requires distinguishing `absent` from `[]`, `[0]`, and `[-1]`, and the suite tests it with four cases per sort.
- **ES:** `RbTree` se expone **sin constructores** y `RbSnapshot` con ellos: la suite no puede leer nodos internos, pero sí una vista de solo lectura con clave, contador, color e hijos. La comprobación de invariantes (orden con límites, raíz negra, rojo-rojo, altura negra, suma de contadores y enlace rojo derecho) vive en `tests/EfficientSortTest.elm`, no en `src/`. **EN:** `RbTree` is exposed **without constructors** and `RbSnapshot` with them: the suite cannot read internal nodes but can read a read-only view with key, count, colour, and children. Invariant checking (bounded order, black root, red-red, black height, count sum, and right red link) lives in `tests/EfficientSortTest.elm`, not in `src/`.
- **ES:** las rotaciones LLRB conservan el color del enlace entrante y comparten los subárboles `a`, `b`, `c`; no copian valores. Su precondición (nodo presente y el hijo correspondiente rojo) la garantizan las llamadas de `insert`, y no se exponen. **EN:** LLRB rotations preserve the incoming link colour and share subtrees `a`, `b`, `c`; they copy no values. Their precondition (present node and the matching red child) is guaranteed by `insert`'s calls, and they are not exposed.
- **ES:** `emit` usa `List.repeat count key ++ emit right acc`, que copia solo el bloque de la clave; la emisión total es lineal, sin concatenar listas completas repetidamente. **EN:** `emit` uses `List.repeat count key ++ emit right acc`, which copies only the key's block; total emission is linear, with no repeated whole-list concatenation.
- **ES:** la suite tiene 97 pruebas en tres grupos: `Sorting` (72: 14 casos más 4 de ausencia por cada uno de los cuatro ordenamientos), `Heap` (12) y `Red-black tree` (13). Los contadores de pruebas y de casos no tienen por qué coincidir: un caso de la tabla se instancia por variante. **EN:** the suite has 97 tests in three groups: `Sorting` (72: 14 cases plus 4 absence tests per each of the four sorts), `Heap` (12), and `Red-black tree` (13). Test and case counts need not match: one table case is instantiated per variant.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado cuando el módulo pertenece a Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation and a worked example for Core modules.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_. / **EN:** Every specification case has its row in _Test coverage_.
- [x] **ES:** Cada desviación del pseudocódigo, representación (incluyendo `Maybe` por restricción para `absent`) o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort) |
| Guía por familias / Family guide | [`implementations/08_Efficient_Sort.md`](https://yorche3.github.io/programming_languages/implementations/08_Efficient_Sort) |
| Primera base del lenguaje / First language reference | [`data_structures_basics`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | [`numbers`](../../foundations/numbers/README.md) |
| Documentación oficial del lenguaje / Language official docs | [Elm — guía oficial / official guide](https://guide.elm-lang.org/) |
| Pruebas / Testing | [`elm-explorations/test`](https://package.elm-lang.org/packages/elm-explorations/test/latest/) |

---

*[← Volver a Algoritmos Puros / Back to Algorithms](../README.md) | [↑ Volver a Core / Back to Core](../../README.md)*
