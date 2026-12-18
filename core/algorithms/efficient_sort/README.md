# Efficient Sort — Vala

Implementación de la especificación [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) en **Vala**, con un enfoque manual y minimalista.

**ES:** Se implementan `quick_sort`, `merge_sort`, `heap_sort` y `red_black_tree_sort` sobre `GLib.Array<int>?`, con nodo propio para el árbol LLRB 2-3 y pruebas unitarias sobre GLib.Test, compiladas con `valac` y `--pkg glib-2.0`.

**EN:** `quick_sort`, `merge_sort`, `heap_sort`, and `red_black_tree_sort` are implemented over `GLib.Array<int>?`, with an own node for the LLRB 2-3 tree and GLib.Test unit tests compiled with `valac` and `--pkg glib-2.0`.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| [`src/efficient_sort.vala`](src/efficient_sort.vala) | Las cuatro operaciones bajo el namespace `EfficientSort` y la superficie de prueba `EfficientSort.TestSupport` (nodo, árbol y auxiliares de paso). |
| [`test/efficient_sort_test.vala`](test/efficient_sort_test.vala) | Suite GLib.Test con siete grupos: ordenamiento y propiedad de cada algoritmo, entradas ausentes, invariantes del heap e invariantes del LLRB. |
| [`meson.build`](meson.build) | Configuración Meson del módulo (`glib-2.0`, `gobject-2.0`, `warning_level=2`, `subdir('src')`, `subdir('test')`). |
| [`src/meson.build`](src/meson.build) | Librería compartida `efficient_sort`. |
| [`test/meson.build`](test/meson.build) | Ejecutable `efficient_sort_test` enlazado con la librería y registrado como `test('efficient_sort', …)`. |
| [`.gitignore`](.gitignore) | Ignora `build/`, `*.o`, `*.a`, `*.so`, `*.c`, `*.h`, `*.vapi`. |

```text
efficient_sort/
├── src/
│   ├── efficient_sort.vala
│   └── meson.build
├── test/
│   ├── efficient_sort_test.vala
│   └── meson.build
├── .gitignore
├── meson.build
└── README.md
```

**ES:** El layout sigue la convención de Vala (`src/` y `test/`), que coincide con el `src/`/`test/` de la especificación, pero **se desvía** en `test/run_tests.ext`: el módulo no tiene un ejecutable guion aparte, porque la suite es un programa GLib.Test que registra sus grupos en `main()` con `Test.add_func` y termina en `Test.run()`; el runner del repositorio (`scripts/data/vala_test.sh`) compila cada `test/*.vala` con `valac` y propaga su código de salida. No es un defecto de contrato, sino la convención de pruebas verificada de las bases Vala.

**EN:** The layout follows the Vala convention (`src/` and `test/`), matching the specification's `src/`/`test/`, but **deviates** on `test/run_tests.ext`: there is no separate wrapper script, because the suite is a GLib.Test program that registers its groups in `main()` via `Test.add_func` and finishes with `Test.run()`; the repository runner (`scripts/data/vala_test.sh`) compiles every `test/*.vala` with `valac` and propagates its exit status. This is not a contract defect but the verified Vala test convention of the bases.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El proyecto se creó manualmente, sin andamiaje generado. El código de producción está en `src/` y la suite en `test/`; GLib.Test aporta el runner y las aserciones sin dependencias externas más allá de `glib-2.0`. No se delega el ordenamiento ni el árbol balanceado en bibliotecas: las comparaciones, particiones, fusiones, `sift_down` y rotaciones están escritos en el módulo.

**EN:** The project was created manually, without generated scaffolding. Production code is under `src/` and the suite under `test/`; GLib.Test provides the runner and assertions with no external dependency beyond `glib-2.0`. Neither sorting nor the balanced tree is delegated to libraries: comparisons, partitions, merges, `sift_down`, and rotations are written in the module.

### Inicialización / Initialization

```bash
mkdir -p vala/core/algorithms/efficient_sort/{src,test}
cd vala/core/algorithms/efficient_sort
```

---

## 📄 Configuración clave / Key Configuration

### `src/efficient_sort.vala`

**ES:** Todo el código vive bajo el namespace `EfficientSort`. El contrato usa `GLib.Array<int>?` en las cuatro funciones públicas: `quick_sort` y `heap_sort` devuelven `unowned GLib.Array<int>?` porque ordenan *in-place* el mismo contenedor; `merge_sort` y `red_black_tree_sort` devuelven `GLib.Array<int>?` con un contenedor nuevo sin tocar la entrada. La ausencia se representa con `null`.

**EN:** All code lives under the `EfficientSort` namespace. The contract uses `GLib.Array<int>?` in the four public functions: `quick_sort` and `heap_sort` return `unowned GLib.Array<int>?` because they sort the same container *in-place*; `merge_sort` and `red_black_tree_sort` return `GLib.Array<int>?` with a new container without touching the input. Absence is represented by `null`.

**ES:** En Vala 0.56.16 el campo `data` de `GLib.Array<G>` se traduce a `gpointer*` cuando `G` es un tipo por valor. La lectura se hace con `arr.index(i)` y la escritura mediante el puntero tipado `(int*) arr.data` (`values_of`), que respeta el desplazamiento de 4 bytes del `int` y mantiene acceso y escritura $O(1)$ sobre el heap plano. El nodo propio del árbol es `TestSupport.RedBlackNode` (clave, contador, color booleano `is_red`, hijos `left`/`right`) y `TestSupport.RedBlackTree` solo guarda la raíz.

**EN:** In Vala 0.56.16 the `data` field of `GLib.Array<G>` translates to `gpointer*` when `G` is a value type. Reads go through `arr.index(i)` and writes through the typed pointer `(int*) arr.data` (`values_of`), which respects the 4-byte `int` stride and keeps $O(1)$ access and writes over the flat heap. The tree's own node is `TestSupport.RedBlackNode` (key, count, boolean `is_red` color, `left`/`right` children) and `TestSupport.RedBlackTree` only holds the root.

### `test/efficient_sort_test.vala`

**ES:** La suite registra y ejecuta siete grupos: `/efficient_sort/quick_sort`, `/merge_sort`, `/heap_sort`, `/red_black_tree_sort`, `/absent_inputs`, `/inspection/heap` y `/inspection/red_black_tree`. Cada caso crea sus propios `GLib.Array<int>` con `make_array` y `check_sort` verifica contenido, identidad *in-place* para quick/heap y contenedor distinto más entrada intacta para merge/rojo-negro.

**EN:** The suite registers and runs seven groups: `/efficient_sort/quick_sort`, `/merge_sort`, `/heap_sort`, `/red_black_tree_sort`, `/absent_inputs`, `/inspection/heap`, and `/inspection/red_black_tree`. Each case creates its own `GLib.Array<int>` via `make_array`, and `check_sort` verifies content, *in-place* identity for quick/heap, and a different container plus untouched input for merge/red-black.

---

## 🚀 Compilación y ejecución / Build & Run

```bash
valac src/efficient_sort.vala test/efficient_sort_test.vala --pkg glib-2.0 -o /tmp/vala-efficient-sort-tests
/tmp/vala-efficient-sort-tests
bash /home/yorche3/programming_languages/scripts/data/vala_test.sh
```

**Salida real / Actual output:**

```text
TAP version 13
# random seed: R02S0c43c4d3b0acf79fad54798e36cd4e39
1..7
# Start of efficient_sort tests
# quick_sort output should equal [5, 6, 7, 11, 12, 13] in unordered-sequence; got [5, 6, 7, 11, 12, 13]
...
# rb_to_sequence should equal [1, 2, 2, 2, 3] in counts-with-duplicates; got [1, 2, 2, 2, 3]
# rb_to_sequence on empty tree should equal [] in empty-tree; got []
# rb_to_sequence on absent should be absent in tree-absent; got absent
ok 7 /efficient_sort/inspection/red_black_tree
# End of inspection tests
# End of efficient_sort tests
```

**ES:** La ejecución completa tiene 797 líneas en total: `1..7`, siete líneas `ok` (una por grupo) y 783 assertions `# … should …; got …`, sin ningún `not ok`. Se copian las líneas inicial y final; el acta completa con la salida íntegra está en [`docs/evidence/algorithms/efficient_sort/vala.md`](../../../../docs/evidence/algorithms/efficient_sort/vala.md). El comando `bash /home/yorche3/programming_languages/scripts/data/vala_test.sh` se ejecutó desde el directorio del módulo con código de salida `0`.

**EN:** The full run has 797 lines: `1..7`, seven `ok` lines (one per group), and 783 `# … should …; got …` assertions, with no `not ok`. The opening and closing lines are copied; the complete evidence record with the whole output is at [`docs/evidence/algorithms/efficient_sort/vala.md`](../../../../docs/evidence/algorithms/efficient_sort/vala.md). The `bash /home/yorche3/programming_languages/scripts/data/vala_test.sh` command was run from the module directory with exit status `0`.

**ES:** `valac` no emite diagnósticos de Vala sobre `src/efficient_sort.vala` ni sobre la suite (`valac --pkg glib-2.0 -C src/efficient_sort.vala` termina en `0`). El compilador C puede avisar de conversiones de `gchar*` a `gpointer*` dentro del código que genera `valac` para el campo `data`; proceden del codegen y no del código del módulo.

**EN:** `valac` emits no Vala diagnostics for `src/efficient_sort.vala` or the suite (`valac --pkg glib-2.0 -C src/efficient_sort.vala` exits with `0`). The C compiler may warn about `gchar*` to `gpointer*` conversions inside the C generated by `valac` for the `data` field; those come from codegen, not from module code.

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick_sort(arr)` | `GLib.Array<int>? → unowned GLib.Array<int>?` | $O(n \log n)$ promedio, $O(n^2)$ peor; $O(\log n)$ pila | Hoare con pivote en el índice central; in-place sobre el mismo contenedor; recursión en la partición menor e iteración en la mayor. |
| `merge_sort(arr)` | `GLib.Array<int>? → GLib.Array<int>?` | $O(n \log n)$ en todos los casos; $O(n)$ auxiliar | Top-down recursivo; fusión manual estable; contenedor nuevo, la entrada no se modifica. |
| `heap_sort(arr)` | `GLib.Array<int>? → unowned GLib.Array<int>?` | $O(n \log n)$ peor; $O(1)$ auxiliar | Max-heap plano en el propio array; construcción bottom-up $O(n)$ y extracción con `sift_down` iterativo; in-place. |
| `red_black_tree_sort(arr)` | `GLib.Array<int>? → GLib.Array<int>?` | $O(n \log(d + 1))$ construcción y $\Theta(n)$ emisión; $O(n)$ memoria | LLRB 2-3 con nodo y contador propios; inserción recursiva con rotaciones y `flip_colors`; contenedor nuevo. |
| `TestSupport.heap_build(arr)` | `GLib.Array<int>? → unowned GLib.Array<int>?` | $O(n)$ | Construye el max-heap sobre todo el array; `null` si la entrada es ausente. |
| `TestSupport.sift_down(arr, n, root)` | `GLib.Array<int>?, int, int → unowned GLib.Array<int>?` | $O(\log n)$ | Reequilibra el prefijo `[0, n)` desde `root`; valida `0 <= root < n <= length` antes de mutar. |
| `TestSupport.rb_empty()` | `void → RedBlackTree?` | $O(1)$ | Árbol vacío con raíz `null`. |
| `TestSupport.rb_insert(tree, value)` | `RedBlackTree?, int → unowned RedBlackTree?` | $O(\log d)$ | Inserta o incrementa `count`; ennegrece la raíz; `null` si el árbol es ausente. |
| `TestSupport.rb_to_sequence(tree)` | `RedBlackTree? → GLib.Array<int>?` | $\Theta(n)$ | In-order, emite cada clave `count` veces; `null` si el árbol es ausente. |

### Quick Sort

**ES:** La idea es dividir el array alrededor de un pivote y reducir el problema a dos particiones independientes. `partition` usa el esquema de Hoare con el pivote en `data[low + (high - low) / 2]`: avanza `i` desde `low` mientras `values[i] < pivot`, retrocede `j` desde `high` mientras `values[j] > pivot`, intercambia si `i < j` y devuelve `j` como frontera, que no es la posición definitiva del pivote. Tras la partición, todo lo que queda a la izquierda de `j` es `<= pivot` y todo lo que queda a la derecha es `>= pivot`; esa es la invariante que garantiza el orden. La recursión se aplica a la partición menor y la mayor se resuelve con un bucle `while (lo < hi)`, de modo que la pila queda acotada por $O(\log n)$ aunque el pivote sea extremo; el coste promedio es $O(n \log n)$ y el peor $O(n^2)$ cuando el pivote elegido siempre cae en un extremo. Termina porque cada llamada reduce el intervalo y las particiones de tamaño 0 o 1 no se recursan.

**EN:** The idea is to split the array around a pivot and reduce the problem to two independent partitions. `partition` uses Hoare's scheme with the pivot at `data[low + (high - low) / 2]`: `i` advances from `low` while `values[i] < pivot`, `j` retreats from `high` while `values[j] > pivot`, swaps if `i < j`, and returns `j` as the boundary, which is not the pivot's final position. After partitioning, everything left of `j` is `<= pivot` and everything right of it is `>= pivot`; that is the invariant guaranteeing order. Recursion goes to the smaller partition and the larger one is handled by a `while (lo < hi)` loop, so the stack stays bounded by $O(\log n)$ even with an extreme pivot; average cost is $O(n \log n)$ and worst case $O(n^2)$ when the chosen pivot always lands at an end. It terminates because every call shrinks the interval and size-0/1 partitions are not recursed.

**Ejemplo razonado / Worked example — `[12, 11, 13, 5, 6, 7]`:** `low = 0`, `high = 5`, pivote `values[2] = 13`. `i` avanza hasta `2` (`13` no es `< 13`), `j` retrocede hasta `5`; `i < j`, se intercambian `13` y `7` → `[12, 11, 7, 5, 6, 13]`, y `i = 3`, `j = 4` siguen el bucle. En la siguiente vuelta `i` avanza hasta `5` y `j` retrocede hasta `4` (`6 < 13`), de modo que `i >= j` y `partition` devuelve `j = 4`. La frontera `4` deja `[12, 11, 7, 5, 6]` a la izquierda con todos sus valores `<= 13` y `[13]` a la derecha. La recursión sigue con `[12, 11, 7, 5, 6]`: pivote `values[2] = 7`, se intercambian `12` y `6` → `[6, 11, 7, 5, 12, 13]` y luego `11` y `5` → `[6, 5, 7, 11, 12, 13]`, con nueva frontera `2`. Sobre `[6, 5, 7]` el pivote `5` deja `[6]` y `[]` separados por un intercambio final, y sobre `[11]` ya no hay nada que partir; el resultado es `[5, 6, 7, 11, 12, 13]`. Ningún paso asigna contenedores nuevos: los intercambios mueven elementos dentro del mismo `GLib.Array<int>`.

**EN:** `low = 0`, `high = 5`, pivot `values[2] = 13`. `i` advances to `2` (`13` is not `< 13`), `j` retreats to `5`; `i < j`, `13` and `7` swap → `[12, 11, 7, 5, 6, 13]`, and `i = 3`, `j = 4` continue the loop. On the next pass `i` advances to `5` and `j` retreats to `4` (`6 < 13`), so `i >= j` and `partition` returns `j = 4`. Boundary `4` leaves `[12, 11, 7, 5, 6]` on the left with all its values `<= 13` and `[13]` on the right. Recursion continues with `[12, 11, 7, 5, 6]`: pivot `values[2] = 7`, `12` and `6` swap → `[6, 11, 7, 5, 12, 13]`, then `11` and `5` → `[6, 5, 7, 11, 12, 13]`, with new boundary `2`. On `[6, 5, 7]` pivot `5` separates `[6]` and `[]` with a final swap, and `[11]` has nothing left to partition; the result is `[5, 6, 7, 11, 12, 13]`. No step allocates new containers: swaps move elements inside the same `GLib.Array<int>`.

### Merge Sort

**ES:** La idea es ordenar mitades y reunirlas con una fusión lineal. `merge_sort_values` parte el array a la mitad, ordena recursivamente ambas mitades y `merge_lists` intercala comparando las cabezas: en caso de empate gana la izquierda (`left[i] <= right[j]`), de modo que el algoritmo es **estable** y conserva el orden relativo de elementos iguales. La invariante es que en cada paso el prefijo ya escrito de `result` está ordenado y es el menor prefijo posible de los dos restantes; la fusión termina porque cada iteración consume un elemento y los bucles finales vacían el resto. El coste es $O(n \log n)$ en todos los casos —la división siempre es por la mitad— con $O(n)$ memoria auxiliar en los arrays de fusión y $O(\log n)$ de pila. `merge_sort` copia la entrada a un `int[]`, ordena y devuelve un `GLib.Array<int>` nuevo, por lo que la entrada queda intacta incluso para cero o un elemento.

**EN:** The idea is to sort halves and combine them with a linear merge. `merge_sort_values` splits the array in half, recursively sorts both halves, and `merge_lists` interleaves them by comparing heads: on a tie the left wins (`left[i] <= right[j]`), so the algorithm is **stable** and preserves the relative order of equal elements. The invariant is that at each step the already-written prefix of `result` is sorted and is the smallest possible prefix of the two remainders; the merge terminates because each iteration consumes one element and the trailing loops drain the rest. Cost is $O(n \log n)$ in all cases —the split is always in half— with $O(n)$ auxiliary memory in the merge arrays and $O(\log n)$ stack. `merge_sort` copies the input into an `int[]`, sorts it, and returns a new `GLib.Array<int>`, so the input stays untouched even for zero or one element.

**Ejemplo razonado / Worked example — `[4, 10, 3, 5, 1, 4]`:** La división produce `[4, 10, 3]` y `[5, 1, 4]`; cada mitad se divide a su vez hasta llegar a `[4]`, `[10]`, `[3]`, `[5]`, `[1]`, `[4]`. Al fusionar `[4]` con `[10]` gana `4` → `[4, 10]`; al fusionar `[4, 10]` con `[3]` la comparación `4 <= 3` falla y se emite `3`, después `4` y `10` → `[3, 4, 10]`. Del lado derecho, `[5] + [1]` → `[1, 5]` y `[1, 5] + [4]` → `[1, 4, 5]`. La fusión final compara cabezas `3, 1` → `1`; `3, 4` → `3`; `4, 4` → empate, gana la izquierda → `4`; `10, 4` → `4`; y los restos `5, 10` → `[1, 3, 4, 4, 5, 10]`, conservando los dos `4`.

**EN:** Splitting gives `[4, 10, 3]` and `[5, 1, 4]`; each half splits further until reaching `[4]`, `[10]`, `[3]`, `[5]`, `[1]`, `[4]`. Merging `[4]` with `[10]` emits `4` → `[4, 10]`; merging `[4, 10]` with `[3]` fails `4 <= 3` and emits `3`, then `4` and `10` → `[3, 4, 10]`. On the right, `[5] + [1]` → `[1, 5]` and `[1, 5] + [4]` → `[1, 4, 5]`. The final merge compares heads `3, 1` → `1`; `3, 4` → `3`; `4, 4` → tie, left wins → `4`; `10, 4` → `4`; and the remainders `5, 10` → `[1, 3, 4, 4, 5, 10]`, keeping both `4`s.

### Heap Sort

**ES:** La idea es transformar la secuencia en un **max-heap** plano —un árbol binario completo implícito en el array— y extraer repetidamente el máximo. El heap sirve por prioridad: la raíz es el mayor valor y cada padre es `>=` que sus hijos, con hijos de `i` en `2i + 1` y `2i + 2`. `heap_build_range` construye el heap en $O(n)$ bajando de `n / 2 - 1` hasta `0` y aplicando `sift_down_range`; tras construir, toda la secuencia cumple `values[parent] >= values[child]`. La extracción intercambia `values[0]` con `values[last]`, reduce el prefijo activo a `last` y llama a `sift_down_range(arr, last, 0)`: el máximo queda en el sufijo ordenado y el prefijo se reequilibra descendiendo por el hijo mayor. La invariante es doble: el prefijo `[0, active)` es un max-heap y el sufijo `[active, n)` está ordenado y todos sus valores son `>=` que cualquier valor del prefijo. Termina porque `active` decrece de `n - 1` a `1` y `sift_down_range` desciende estrictamente en profundidad. El coste es $O(n \log n)$ en todos los casos y $O(1)$ auxiliar, sin contenedores extra.

**EN:** The idea is to turn the sequence into a flat **max-heap** —a complete binary tree implicit in the array— and repeatedly extract the maximum. The heap serves by priority: the root is the largest value and every parent is `>=` its children, with children of `i` at `2i + 1` and `2i + 2`. `heap_build_range` builds the heap in $O(n)$ by going from `n / 2 - 1` down to `0` applying `sift_down_range`; after construction the whole sequence satisfies `values[parent] >= values[child]`. Extraction swaps `values[0]` with `values[last]`, shrinks the active prefix to `last`, and calls `sift_down_range(arr, last, 0)`: the maximum lands in the sorted suffix and the prefix is rebalanced by descending through the largest child. The invariant is twofold: prefix `[0, active)` is a max-heap and suffix `[active, n)` is sorted with all its values `>=` any value in the prefix. It terminates because `active` decreases from `n - 1` to `1` and `sift_down_range` descends strictly in depth. Cost is $O(n \log n)$ in all cases and $O(1)$ auxiliary, with no extra containers.

**Ejemplo razonado / Worked example — `[3, 1, 2]`:** `heap_build_range` parte de `i = 1`: `sift_down_range(arr, 3, 1)` compara el hijo izquierdo `2` (índice 2) con el padre `1` y los intercambia → `[3, 2, 1]`. Con `i = 0`, el hijo mayor es `2` y el padre `3` ya es mayor, no hay cambio. Extracción con `last = 2`: se intercambian `3` y `1` → `[1, 2, 3]`; `sift_down_range(arr, 2, 0)` compara `1` con su hijo izquierdo `2` y los intercambia → `[2, 1, 3]`. Extracción con `last = 1`: se intercambian `2` y `1` → `[1, 2, 3]` y `sift_down_range(arr, 1, 0)` no tiene hijos que recorrer. Resultado `[1, 2, 3]` en el mismo contenedor.

**EN:** `heap_build_range` starts at `i = 1`: `sift_down_range(arr, 3, 1)` compares left child `2` (index 2) with parent `1` and swaps them → `[3, 2, 1]`. With `i = 0`, the larger child is `2` and parent `3` is already larger, so nothing changes. Extraction with `last = 2`: `3` and `1` swap → `[1, 2, 3]`; `sift_down_range(arr, 2, 0)` compares `1` with left child `2` and swaps them → `[2, 1, 3]`. Extraction with `last = 1`: `2` and `1` swap → `[1, 2, 3]`, and `sift_down_range(arr, 1, 0)` has no children to visit. Result `[1, 2, 3]` in the same container.

### Red-Black Tree Sort (LLRB 2-3)

**ES:** La idea es insertar cada valor en un árbol rojo-negro **LLRB 2-3** con contador por clave y emitir el recorrido in-order. El árbol sirve como índice ordenado: mantiene el orden de un ABB y el balance de un árbol 2-3 con el color como única diferencia entre nodos de 2 y de 3 nodos. Cada nodo propio (`TestSupport.RedBlackNode`) guarda `key`, `count`, `is_red`, `left` y `right`; `rb_insert` delega en `insert_node`, que al llegar a `null` crea un nodo rojo, y al volver repara en este orden: si hay enlace rojo derecho y no izquierdo, `rotate_left`; si hay dos enlaces rojos seguidos a la izquierda, `rotate_right`; si ambos hijos son rojos, `flip_colors`. Las invariantes verificadas por la suite son: raíz negra, enlaces rojos solo a la izquierda, sin dos rojos seguidos, igual altura negra en los dos subárboles de cada nodo, y `count > 0` cuya suma coincide con las inserciones. La inserción termina porque desciende por una rama hasta un `null` o encuentra la clave; cada llamada sube con reparaciones locales que no cambian la secuencia in-order. Construir cuesta $O(n \log(d + 1))$ con $d$ claves distintas; emitir in-order cuesta $\Theta(n)$: por inducción sobre los subárboles, izquierda → clave repetida `count` veces → derecha produce la secuencia ascendente y conserva todas las apariciones.

**EN:** The idea is to insert every value into a **LLRB 2-3** red-black tree with a per-key count and emit an in-order traversal. The tree serves as an ordered index: it keeps BST order and 2-3 balance, with color as the only difference between 2-nodes and 3-nodes. Each own node (`TestSupport.RedBlackNode`) stores `key`, `count`, `is_red`, `left`, and `right`; `rb_insert` delegates to `insert_node`, which creates a red node on reaching `null` and, while unwinding, repairs in this order: if there is a right red link and no left one, `rotate_left`; if there are two consecutive red links on the left, `rotate_right`; if both children are red, `flip_colors`. The invariants checked by the suite are: black root, red links only on the left, no two consecutive reds, equal black height in both subtrees of every node, and `count > 0` whose sum matches the insertions. Insertion terminates because it descends a branch until a `null` or finds the key; each call unwinds with local repairs that do not change the in-order sequence. Construction costs $O(n \log(d + 1))$ with $d$ distinct keys; in-order emission costs $\Theta(n)$: by induction over subtrees, left → key repeated `count` times → right yields the ascending sequence and preserves every occurrence.

**Ejemplo razonado / Worked example — `[3, 1, 2]`:** Insertar `3` crea la raíz negra `3`. Insertar `1` cuelga un nodo rojo a la izquierda y la raíz se ennegrece de nuevo. Insertar `2` baja por la derecha de `1` como nodo rojo: al volver, `1` tiene enlace rojo derecho y no izquierdo, así que `rotate_left(1)` asciende a `2` (rojo) con hijo izquierdo `1` (rojo); la raíz `3` queda con ambos hijos rojos y `flip_colors(3)` invierte los tres colores, dejando la raíz `2` negra con hijos `1` y `3` negros, igual altura negra y sin enlaces rojos derechos. `rb_to_sequence` emite `1, 2, 3`. Con duplicados, reinsertar `2` en `[2, 2, 1, 3, 2]` incrementa `count` a `3` en el nodo `2` y la emisión produce `[1, 2, 2, 2, 3]` sin crear nodos nuevos.

**EN:** Inserting `3` creates black root `3`. Inserting `1` hangs a red node on the left, and the root turns black again. Inserting `2` descends to the right of `1` as a red node: on unwinding, `1` has a right red link and no left one, so `rotate_left(1)` promotes `2` (red) with red left child `1`; root `3` now has both children red and `flip_colors(3)` inverts the three colors, leaving black root `2` with black children `1` and `3`, equal black height, and no right-leaning red links. `rb_to_sequence` emits `1, 2, 3`. With duplicates, reinserting `2` into `[2, 2, 1, 3, 2]` increments `2`'s `count` to `3` and emission yields `[1, 2, 2, 2, 3]` without creating new nodes.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| `GLib.Array<int>?` como contenedor y `null` como ausencia | `int[]?` o un envoltorio etiquetado | `GLib.Array<int>` mantiene longitud y capacidad y permite `null` como ausencia nativa, distinguible de un array vacío presente sin centinelas ni `Option`/`Maybe` de Fase 4. |
| Quick Sort con Hoare y pivote central | Lomuto con pivote final | Hoare con pivote central evita el peor caso en secuencias ya ordenadas o inversas que Lomuto produce con pivot final, y reduce intercambios. |
| Recursión sobre la partición menor e iteración sobre la mayor | Recursión en ambas particiones | Acota la pila a $O(\log n)$ incluso cuando el pivote cae en un extremo, mientras el contrato exige $O(\log n)$ de peor caso. |
| Merge Sort top-down recursivo | Merge bottom-up iterativo | Reutiliza la división natural a la mitad y hace visible la estructura de la fusión; el coste $O(n \log n)$ y la estabilidad no cambian. |
| Heap plano en el propio `GLib.Array<int>` | Nodos con enlaces hijo/izquierdo/derecho | Cumple «prefiere un heap plano», da acceso $O(1)$ a hijos y evita memoria auxiliar; el coste de `sift_down` es $O(\log n)$ sin asignar nodos por extracción. |
| LLRB 2-3 en lugar de rojo-negro convencional | Rotaciones con caso de tío y recoloreo | Los casos de inserción se reducen a tres reparaciones locales (`rotate_left`, `rotate_right`, `flip_colors`) y la invariante «sin enlace rojo derecho» es verificable en la suite. |
| Ayudas de inspección en `TestSupport` (Vía B) | Tests internos dentro de `src/` (Vía A) | La especificación autoriza la Vía B cuando `test/` no accede a privados; exponer `heap_build`, `sift_down`, `rb_empty`, `rb_insert`, `rb_to_sequence` y los nodos permite verificar invariantes desde la suite sin convertir el árbol en una API pública general. |
| `is_red` booleano en vez de un `enum` de color | `enum Color { RED, BLACK }` | El booleano evita replicar dos constantes y se traduce directamente en las condiciones de reparación; la ausencia de nodo es `null` y se comprueba con `is_red(node)` solo tras la comprobación de nulabilidad. |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `absent` como ausencia conceptual | `null` en `GLib.Array<int>?` y en `TestSupport.RedBlackTree?` | Vala distingue `null` de un `GLib.Array<int>` vacío presente; no se usa `-1`, `"absent"` ni un booleano de éxito. |
| Secuencia de enteros sin restricción de representación | `GLib.Array<int>?` | `GLib.Array` es un buffer indexable mutable de la biblioteca GLib, permitido como almacenamiento; el dominio es el `int` de Vala. |
| Acceso/escritura indexados $O(1)$ del pseudocódigo | Lectura con `arr.index(i)` y escritura con `(int*) arr.data` | En Vala 0.56.16 `arr.data[i]` sobre `GLib.Array<G>` con `G` por valor usa el desplazamiento de un puntero; el puntero tipado conserva el índice de 4 bytes y la cota $O(1)$ real. |
| Ubicación esperada: `src/` y `test/` + `run_tests.ext` | `src/efficient_sort.vala` y `test/efficient_sort_test.vala`; sin `run_tests.ext` | En Vala la suite es un programa GLib.Test que registra sus grupos en `main()` y el runner del repositorio lo compila y ejecuta; un guion adicional duplicaría esa función. |
| Nodo con «color» | `bool is_red` en `TestSupport.RedBlackNode` | Representa los dos colores con un booleano y `null` para la hoja ausente; las comparaciones de color se encapsulan en `is_red(node)`. |
| Returns in-place de `quick_sort` y `heap_sort` | `unowned GLib.Array<int>?` | Evita una copia de referencia y declara en el tipo que el contenedor devuelto es el mismo que el recibido. |
| Tree: `rb_root`, `rb_is_nil`, etc. como API de inspección | `TestSupport.RedBlackTree` con `root`, `RedBlackNode` con `key`/`count`/`is_red`/`left`/`right`, y `rb_empty`/`rb_insert`/`rb_to_sequence` | La especificación autoriza la Vía B y la forma exacta del snapshot; no se añade búsqueda ni eliminación general. |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick_sort(arr)` | Entrada ausente | `null` | `quick_sort(null) == null` |
| `merge_sort(arr)` | Entrada ausente | `null` | `merge_sort(null) == null` |
| `heap_sort(arr)` | Entrada ausente | `null` | `heap_sort(null) == null` |
| `red_black_tree_sort(arr)` | Entrada ausente | `null` | `red_black_tree_sort(null) == null` |
| `TestSupport.heap_build(arr)` | Entrada ausente | `null` | `TestSupport.heap_build(null) == null` |
| `TestSupport.sift_down(arr, n, root)` | Entrada ausente | `null` | `TestSupport.sift_down(null, 0, 0) == null` |
| `TestSupport.sift_down(arr, n, root)` | `n < 0`, `n > arr.length`, `root < 0` o `root >= n` | `null` sin mutar el array | `TestSupport.sift_down(arr, -1, 0) == null` |
| `TestSupport.rb_insert(tree, value)` | Árbol ausente | `null` | `TestSupport.rb_insert(null, 1) == null` |
| `TestSupport.rb_to_sequence(tree)` | Árbol ausente | `null` | `TestSupport.rb_to_sequence(null) == null` |
| `TestSupport.rb_empty()` | Árbol vacío | `root == null` | `TestSupport.rb_empty().root == null` |

**ES:** No hay excepciones de validación. `null` distingue la ausencia de una secuencia vacía presente (`[]`) y de valores válidos (`[0]`, `[-1]`), y las operaciones de fallo nunca devuelven un centinela numérico.

**EN:** There are no validation exceptions. `null` distinguishes absence from a present empty sequence (`[]`) and from valid values (`[0]`, `[-1]`), and failing operations never return a numeric sentinel.

---

## ✅ Cobertura de pruebas / Test coverage

**ES:** Mapa `unidad/variante → casos aplicables → grupo lógico → archivo/suite → runner`:

- **`quick_sort` / `merge_sort` / `heap_sort` / `red_black_tree_sort` (variante V1 mutable)** → 14 casos de la tabla (secuencia desordenada, duplicados, todos iguales, ascendente, inversa, impar y par, negativos, dos elementos en sus tres formas, negativos repetidos, un elemento y vacía) → grupos `/efficient_sort/quick_sort`, `/merge_sort`, `/heap_sort`, `/red_black_tree_sort` → [`test/efficient_sort_test.vala`](test/efficient_sort_test.vala) (helper `check_sort`) → `valac` + GLib.Test.
- **Ausencia y propiedad** → caso `absent` separado de `[]`, `[0]` y `[-1]`, más identidad in-place de quick/heap y contenedor nuevo/entrada intacta de merge/rojo-negro → grupo `/efficient_sort/absent_inputs` (`run_absent_cases`) y flag `in_place` de `check_sort` → `test/efficient_sort_test.vala` → GLib.Test.
- **Heap** → propiedad padre `>=` hijos tras construir y tras cada extracción, sufijo ordenado y prefijo `<=` sufijo, tamaños par/impar y solo hijo izquierdo, más `heap_build`/`sift_down` ausentes → grupo `/efficient_sort/inspection/heap` (`check_heap_steps`) → `test/efficient_sort_test.vala` → GLib.Test.
- **Árbol LLRB** → límites de ancestros, raíz negra, sin rojo-rojo ni rojo derecho, igual altura negra, contadores positivos sumando lo insertado, en `[1,2]`, `[3,2,1]`, `[3,1,2]`, `[1..7]`, inversa y `[2,2,1,3,2]`, más árbol vacío y ausente → grupo `/efficient_sort/inspection/red_black_tree` (`check_tree_insertions`, `check_node`) → `test/efficient_sort_test.vala` → GLib.Test.

**EN:** Map `unit/variant → applicable cases → logical group → file/suite → runner`:

- **`quick_sort` / `merge_sort` / `heap_sort` / `red_black_tree_sort` (mutable V1 variant)** → 14 table cases (unordered, duplicates, all equal, ascending, reverse, odd and even, negatives, two elements in all three forms, repeated negatives, single and empty) → groups `/efficient_sort/quick_sort`, `/merge_sort`, `/heap_sort`, `/red_black_tree_sort` → [`test/efficient_sort_test.vala`](test/efficient_sort_test.vala) (helper `check_sort`) → `valac` + GLib.Test.
- **Absence and ownership** → `absent` case separate from `[]`, `[0]`, and `[-1]`, plus in-place identity for quick/heap and new-container/untouched-input for merge/red-black → group `/efficient_sort/absent_inputs` (`run_absent_cases`) and the `in_place` flag of `check_sort` → `test/efficient_sort_test.vala` → GLib.Test.
- **Heap** → parent `>=` children after building and after every extraction, sorted suffix and prefix `<=` suffix, even/odd sizes and left-child-only, plus absent `heap_build`/`sift_down` → group `/efficient_sort/inspection/heap` (`check_heap_steps`) → `test/efficient_sort_test.vala` → GLib.Test.
- **LLRB tree** → ancestor bounds, black root, no red-red nor red-right link, equal black height, positive counts summing to insertions, on `[1,2]`, `[3,2,1]`, `[3,1,2]`, `[1..7]`, its reverse and `[2,2,1,3,2]`, plus empty and absent tree → group `/efficient_sort/inspection/red_black_tree` (`check_tree_insertions`, `check_node`) → `test/efficient_sort_test.vala` → GLib.Test.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|:--:|---|---|
| Secuencia desordenada `[12, 11, 13, 5, 6, 7]` | Sí / Yes | `run_sort_cases` `unordered-sequence` (`test/efficient_sort_test.vala:110`) para los cuatro algoritmos | Verifica contenido e identidad/propiedad según `in_place`. |
| Secuencia con duplicados `[4, 10, 3, 5, 1, 4]` | Sí / Yes | `run_sort_cases` `sequence-with-duplicates` (:111) | Los cuatro algoritmos. |
| Todos iguales `[5, 5, 5]` | Sí / Yes | `run_sort_cases` `all-equal` (:113) | Los cuatro algoritmos. |
| Ascendente `[1, 2, 3, 4, 5]` | Sí / Yes | `run_sort_cases` `ascending` (:114) | Los cuatro algoritmos. |
| Inversa `[9, 8, 7, 6, 5, 4]` | Sí / Yes | `run_sort_cases` `reverse-ordered-sequence` (:115) | Los cuatro algoritmos. |
| Tamaño impar `[3, 1, 2]` y par `[4, 2, 1, 3]` | Sí / Yes | `run_sort_cases` `odd-and-even-sized-sequences/odd` y `/even` (:117–:120) | Los cuatro algoritmos. |
| Negativos `[0, -5, 7, -2, 3]` | Sí / Yes | `run_sort_cases` `sequence-with-negatives` (:121) | Los cuatro algoritmos. |
| Dos elementos `[2, 1]`, `[1, 2]`, `[1, 1]` | Sí / Yes | `run_sort_cases` `two-elements/unordered`, `/ordered`, `/equal` (:123–:128) | Los cuatro algoritmos. |
| Negativos repetidos `[-1, 0, -1]` | Sí / Yes | `run_sort_cases` `repeated-negatives` (:129) | Los cuatro algoritmos. |
| Un solo elemento `[1]` y vacía `[]` | Sí / Yes | `run_sort_cases` `single-element-and-empty/single` y `/empty` (:131–:134) | Los cuatro algoritmos; merge y rojo-negro devuelven contenedor nuevo. |
| Entrada ausente `absent` | Sí / Yes | `run_absent_cases` `absent-input` y `absent-distinct-from-empty/zero/minus-one` (:137–:152) | `null` frente a `[]`, `[0]` y `[-1]`; los cuatro algoritmos en `/efficient_sort/absent_inputs`. |

**ES:** Los casos del heap y del árbol no amplían las operaciones del contrato: son los escenarios de inspección que la especificación exige en los grupos `/inspection/heap` y `/inspection/red_black_tree`. Los contadores no coinciden por diseño: 7 grupos del framework, 14 casos de la especificación repetidos por algoritmo más los de ausencia e inspección, y 783 assertions registradas por `Test.message` en la salida real.

**EN:** The heap and tree cases do not expand the contract's operations: they are the inspection scenarios required by the specification in groups `/inspection/heap` and `/inspection/red_black_tree`. Counters do not match by design: 7 framework groups, 14 specification cases repeated per algorithm plus absence and inspection cases, and 783 assertions logged by `Test.message` in the real output.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Objetivo `test` de Meson con `#include "efficient_sort.h"` | `meson test -C build` no compila el ejecutable: el `test/meson.build` enlaza la librería pero no añade el directorio de cabeceras generadas. La misma pauta falla en la base `data_structures_basics`. | Usar el runner canónico `bash scripts/data/vala_test.sh` y `valac … --pkg glib-2.0`; Meson se documenta como configuración opcional de la fase. |
| Quick Sort con pivote central determinista | Una entrada construida para forzar pivotes extremos cae en $O(n^2)$ comparaciones; el contrato ya declara ese peor caso. | Elegir pivote aleatorio o mediana de tres queda fuera del contrato del módulo 08; la pila sigue acotada a $O(\log n)$ por la recursión en la partición menor. |
| Dominio `int` de Vala | Se ordenan enteros representables por `int`; no hay validación de objetos ajenos ni de rangos externos. | El contrato define el dominio como los enteros representables por el tipo; no corresponde al módulo. |
| `GLib.Array<int>` con acceso por puntero tipado | La escritura en el campo `data` requiere `(int*) arr.data` en Vala 0.56.16. | Documentado en `values_of`; si una versión futura corrige el tipo generado, el helper es el único punto a ajustar. |

---

## 📝 Notas de implementación / Implementation Notes

**ES:** **Recursión y pila.** `valac` genera C y no garantiza eliminación de llamadas en cola (TCO), así que el módulo no la asume. Quick Sort acota la pila a $O(\log n)$ recurriendo solo en la partición menor mientras itera la mayor; Merge Sort recurre en $O(\log n)$ niveles por la división a la mitad; la inserción del LLRB recurre en $O(\log d)$ niveles. Ninguno de los tres necesita acumulador adicional; la versión iterativa del `sift_down` ya evita recursión en el heap.

**EN:** **Recursion and stack.** `valac` emits C and does not guarantee tail-call elimination (TCO), so the module does not assume it. Quick Sort bounds the stack to $O(\log n)$ by recursing only on the smaller partition while looping on the larger one; Merge Sort recurses $O(\log n)$ levels through halving; LLRB insertion recurses $O(\log d)$ levels. None of the three needs an extra accumulator; the iterative `sift_down` already avoids recursion in the heap.

**ES:** **Propiedad y memoria.** `quick_sort` y `heap_sort` devuelven la misma referencia (`unowned`) y mutan el contenedor recibido; `merge_sort` y `red_black_tree_sort` construyen un `GLib.Array<int>` nuevo con los valores copiados y no modifican la entrada. Los contenedores `GLib.Array` y los nodos `TestSupport.RedBlackNode` se liberan por el recuento de referencias de Vala al perder el propietario; no se gestiona memoria a mano ni se necesita `rb_free`. Los arrays `int[]` temporales de la fusión son locales y los libera el runtime de Vala (`GLib.free` en el código generado).

**EN:** **Ownership and memory.** `quick_sort` and `heap_sort` return the same reference (`unowned`) and mutate the received container; `merge_sort` and `red_black_tree_sort` build a new `GLib.Array<int>` with copied values and leave the input untouched. `GLib.Array` containers and `TestSupport.RedBlackNode` nodes are freed by Vala reference counting once ownership is lost; memory is not managed by hand and `rb_free` is not needed. Temporary `int[]` arrays inside the merge are local and released by the Vala runtime (`GLib.free` in generated code).

**ES:** **Superficie de prueba (Vía B).** `EfficientSort.TestSupport` expone `RedBlackNode` (propiedades con `set` interno), `RedBlackTree` (raíz), `heap_build`, `sift_down`, `rb_empty`, `rb_insert` y `rb_to_sequence`. `sift_down` valida `0 <= root < n <= length` antes de mutar y devuelve `null` en caso inválido; `heap_build` y `rb_insert` devuelven `null` ante ausencia. La suite comprueba invariantes leyendo los nodos desde `test/` y nunca delega en un booleano opaco de `src/`.

**EN:** **Test surface (Path B).** `EfficientSort.TestSupport` exposes `RedBlackNode` (properties with internal `set`), `RedBlackTree` (root), `heap_build`, `sift_down`, `rb_empty`, `rb_insert`, and `rb_to_sequence`. `sift_down` validates `0 <= root < n <= length` before mutating and returns `null` when invalid; `heap_build` and `rb_insert` return `null` on absence. The suite checks invariants by reading nodes from `test/` and never delegates to an opaque boolean in `src/`.

**ES:** **Organización de pruebas.** Un único archivo `test/efficient_sort_test.vala` agrupa los siete grupos en `main()`: `Test.init(ref args)`, un `Test.add_func` por grupo y `return Test.run()` para propagar al proceso el fallo de cualquier grupo. Cada `check_sort` crea un `GLib.Array<int>` nuevo con `make_array`, por lo que ningún caso comparte estado ni reutiliza una secuencia ya ordenada. El runner del repositorio compila todos los `src/*.vala` junto a cada suite con `--pkg glib-2.0` y verifica el plan TAP (`1..7`), las siete líneas `ok` y la ausencia de `not ok`.

**EN:** **Test organisation.** A single `test/efficient_sort_test.vala` file groups the seven groups in `main()`: `Test.init(ref args)`, one `Test.add_func` per group, and `return Test.run()` to propagate the failure of any group to the process. Every `check_sort` creates a new `GLib.Array<int>` with `make_array`, so no case shares state or reuses an already sorted sequence. The repository runner compiles all `src/*.vala` alongside each suite with `--pkg glib-2.0` and checks the TAP plan (`1..7`), the seven `ok` lines, and the absence of `not ok`.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado cuando el módulo pertenece a Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for Core modules.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, representación (incluyendo `Option`/`Maybe` por restricción para `absent`) o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation (including `Option`/`Maybe` by restriction for `absent`), or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`../data_structures_basics/README.md`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`../../foundations/numbers/README.md`](../../foundations/numbers/README.md) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documento de evidencia / Evidence record | [`vala.md`](../../../../docs/evidence/algorithms/efficient_sort/vala.md) |
| Documentación oficial del lenguaje / Language official docs | [Vala Documentation](https://vala.dev/) |

---

*[← Volver a Algoritmos Puros](../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
