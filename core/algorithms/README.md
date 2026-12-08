# Algorithms Pure — Elm

> **Core Algorithms · Elm 0.19.1**

Implementaciones de la [Fase 1 — Algoritmos Puros](https://yorche3.github.io/programming_languages/ROADMAP/#fase-1--algoritmos-puros--algorithms-pure-) en **Elm**: ordenamientos elementales, estructuras de datos propias, ordenamientos óptimos y distribuidos, y búsqueda.

Los módulos de esta fase trabajan sobre listas de Elm (`List Int`), que son inmutables: ningún algoritmo ordena *in-place*.

---

## 📂 Proyectos

| Proyecto | Especificación | Conceptos clave |
|----------|---------------|-----------------|
| [`naive_sort/`](naive_sort/) | [05_Naive_Sort](https://yorche3.github.io/programming_languages/core/algorithms/05_Naive_Sort/) | `case` + pattern matching sobre listas, recursión estructural, tuplas como retorno múltiple, privacidad vía `exposing`, `elm-test` |
| [`data_structures_basics/`](data_structures_basics/) | [06_Data_Structures_Basics](https://yorche3.github.io/programming_languages/core/algorithms/06_Data_Structures_Basics/) | Tipos algebraicos recursivos, `Node` compartido, `LinkedList`/`Stack`/`Queue` inmutables, `Maybe ( Int, Stack )` en extracción, `elm-test` (`cd data_structures_basics && elm-test`) |
| [`data_structures_advanced/`](data_structures_advanced/) | [07_Data_Structures_Advanced](https://yorche3.github.io/programming_languages/core/algorithms/07_Data_Structures_Advanced/) | Tipos algebraicos recursivos e inmutables, composición de nodo base (`Node`), `TreeNode`/`BinaryTree` (BST con recorridos y borrado de dos hijos), `GraphNode`/`Graph` (registro de vértices y adyacencias ordenadas manuales), `elm-test` (`cd data_structures_advanced && elm-test`) |
| [`efficient_sort/`](efficient_sort/) | [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) | `quickSort`, `mergeSort`, `heapSort` y `redBlackTreeSort` sobre listas inmutables, heap plano en `Array` persistente, árbol LLRB 2-3 con contador por clave, superficie de inspección (`heapBuild`, `siftDown`, `rbSnapshot`), `elm-test` con 97 pruebas (`cd efficient_sort && elm-test`) |

---

## 🧭 Mapa de aprendizaje

```mermaid
graph LR
    D["foundations/numbers<br/>Rec / Acc / Ite"] -->|"recursión + pattern matching"| A["algorithms/naive_sort<br/>selection / bubble / insertion"]
    A -->|"ADT sobre listas"| B["algorithms/data_structures_basics<br/>LinkedList / Stack / Queue"]
    B -->|"árboles y grafos con ADT"| C["algorithms/data_structures_advanced<br/>BinaryTree / Graph"]
    C -->|"divide y vencerás + estructuras"| E["algorithms/efficient_sort<br/>quick / merge / heap / LLRB"]
```

| Paso | Proyecto | Aprendes |
|------|----------|----------|
| **1** | `naive_sort` | `case` con pattern matching sobre listas, recursión en lugar de bucles, bandera `swapped` devuelta como valor, privacidad declarada en `exposing` |
| **2** | `data_structures_basics` | Tipos algebraicos recursivos como nodos enlazados, estructuras inmutables, `Maybe` para extracciones fallidas |
| **3** | `data_structures_advanced` | ADT recursivos jerárquicos (`TreeNode`/`BinaryTree`), composición de nodo base, grafos dirigidos con adyacencias canónicas ordenadas |
| **4** | `efficient_sort` | Divide y vencerás (quick, merge), heap plano sobre `Array` persistente, árbol LLRB 2-3 con contadores, coste real de las estructuras persistentes |

---

## 🛠️ Requisitos comunes

```bash
# Elm CLI
npm install -g elm

# elm-test (para ejecutar tests/)
npm install -g elm-test
```

---

## 🏗️ Conceptos de Elm demostrados

| Concepto | Proyecto | Descripción |
|----------|----------|-------------|
| Pattern matching sobre listas | `naive_sort` | `[]` y `first :: rest` separan casos base y recursivos |
| Recursión estructural | `naive_sort` | Sustituye a los bucles `for`/`while` del pseudocódigo |
| Tuplas como retorno múltiple | `naive_sort` | `(List Int, Bool)` devuelve la lista y la bandera `swapped` |
| Privacidad por `exposing` | `naive_sort` | Sólo las funciones del contrato son públicas |
| Anotaciones de tipo | `naive_sort` | `List Int -> List Int`, `Int -> List Int -> (Int, List Int)` |
| `elm-test` | `naive_sort` | `describe`, `test`, `Expect.equal`; 21 tests |
| Tipos algebraicos recursivos | `data_structures_basics` | `Node`, `LinkedList`, `Stack` y `Queue` enlazados a mano, sin `List` ni `Dict` |
| `Maybe` con tupla | `data_structures_basics` | `stackPop` y `queueDequeue` devuelven `Maybe ( Int, estructura )` |
| Composición de nodo base | `data_structures_advanced` | `TreeNode` y `GraphNode` reutilizan el tipo base `Node` embebiendo el valor |
| Árbol binario de búsqueda | `data_structures_advanced` | ADT recursivo `BinaryTree` con recorridos (in-order, pre-order, post-order) y borrado con reemplazo por sucesor in-order |
| Grafo dirigido enlazado | `data_structures_advanced` | `Graph` y `GraphNode` con adyacencias canónicas ordenadas y sin hash/sets de biblioteca |
| Divide y vencerás | `efficient_sort` | Partición en tres grupos con pivote central, fusión estable top-down |
| `Array` persistente | `efficient_sort` | Heap plano con `Array.get`/`Array.set` en `O(log n)` y coste `O(n log² n)` |
| Árbol LLRB 2-3 | `efficient_sort` | `RbTree` opaco con `count` por clave, reparaciones por rotación y cambio de color, emisión in-order |
| Superficie de inspección | `efficient_sort` | `heapBuild`, `siftDown`, `rbEmpty`, `rbInsert`, `rbToSequence` y `RbSnapshot` para verificar invariantes desde `tests/` |
| `elm-test` | `efficient_sort` | 97 pruebas en tres grupos (`Sorting`, `Heap`, `Red-black tree`) |

---

## 📁 Estructura general

```text
algorithms/
└── naive_sort/
    ├── elm.json
    ├── src/
    │   └── NaiveSort.elm
    ├── tests/
    │   └── NaiveSortTest.elm
    └── README.md
└── data_structures_basics/
    ├── elm.json
    ├── src/
    │   └── DataStructuresBasics.elm
    ├── tests/
    │   └── DataStructuresBasicsTest.elm
    └── README.md
└── data_structures_advanced/
    ├── elm.json
    ├── src/
    │   └── DataStructuresAdvanced.elm
    ├── tests/
    │   └── DataStructuresAdvancedTest.elm
    └── README.md
└── efficient_sort/
    ├── elm.json
    ├── src/
    │   └── EfficientSort.elm
    ├── tests/
    │   └── EfficientSortTest.elm
    └── README.md
```

---

### 🌐 Otras implementaciones / Other implementations

Este proyecto también está implementado en otros lenguajes. Explora el [repositorio principal](https://github.com/yorche3/programming_languages) para ver todas las versiones.

---

## ▶️ Siguiente / Next

👉 Continúa con los módulos pendientes de esta fase en el [Roadmap](https://yorche3.github.io/programming_languages/ROADMAP/).
👉 Continue with the pending modules of this phase in the [Roadmap](https://yorche3.github.io/programming_languages/ROADMAP/).

---

*[← Volver a Core](../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
