/* efficient_sort — Quick Sort, Merge Sort, Heap Sort y rojo-negro LLRB (2-3).
 *
 * Especificación: 08_Efficient_Sort
 *
 * Contrato: las cuatro operaciones reciben `GLib.Array<int>?` y devuelven
 * `null` cuando la entrada es `null` (ausencia), distinta de una secuencia
 * vacía presente. `quick_sort` y `heap_sort` ordenan in situ y devuelven el
 * mismo contenedor (`unowned`); `merge_sort` y `red_black_tree_sort` devuelven
 * un `GLib.Array<int>` nuevo sin modificar la entrada.
 *
 * Adecuaciones declaradas:
 *   - **Ausencia**: `GLib.Array<int>?` con `null`, la forma nativa de Vala; el
 *     contrato la usa porque `GLib.Array<int>` no distingue ausencia de vacío.
 *   - **Acceso y escritura en `GLib.Array<int>`**: en Vala 0.56.16 el campo
 *     `data` de `GLib.Array<G>` se traduce a `gpointer*` cuando `G` es un tipo
 *     por valor, así que `arr.data[i]` usa el desplazamiento de un puntero (8
 *     bytes) en vez del de un `int` (4). La lectura va por `arr.index(i)` y la
 *     escritura por un puntero tipado `(int*) arr.data`, que sí respeta el
 *     tamaño del elemento. Sin ese puntero no hay escritura O(1) en el
 *     contenedor que exige el ordenamiento in situ.
 *   - **Heap plano**: el montículo vive en el propio `GLib.Array<int>`; los
 *     hijos de `i` son `2 * i + 1` y `2 * i + 2`, sin nodos auxiliares.
 *   - **Árbol**: `TestSupport.RedBlackNode` es el nodo propio (clave, contador,
 *     color e hijos) y `TestSupport.RedBlackTree` guarda la raíz. LLRB 2-3 sin
 *     enlace al padre: `count` conserva los duplicados y ninguna inserción deja
 *     un enlace rojo inclinado a la derecha.
 *
 * Indicadores de fallo (valores representables, sin excepciones):
 *   - **null**: las cuatro operaciones con entrada ausente; `heap_build` y
 *     `sift_down` con `arr == null`; `sift_down` con `n > arr.length`,
 *     `n < 0`, `root < 0` o `root >= n` (sin mutar el array); `rb_insert` con
 *     árbol ausente; `rb_to_sequence` con árbol ausente. `rb_root` de un árbol
 *     vacío es `null`.
 */

namespace EfficientSort {

    /* Puntero a los elementos del contenedor con el tipo real de almacenamiento
     * (`gint`), no con el `gpointer` que Vala asigna al campo genérico `data`. */
    private int* values_of(GLib.Array<int> arr) {
        return (int*) arr.data;
    }

    private void swap_values(GLib.Array<int> arr, int i, int j) {
        int* values = values_of(arr);
        int temp = values[i];
        values[i] = values[j];
        values[j] = temp;
    }

    /* --- Quick Sort ------------------------------------------------------ */

    /* Hoare con pivote en el índice central. Devuelve una frontera `j` con
     * `low <= j < high`: no es la posición final del pivote. */
    private int partition(GLib.Array<int> data, int low, int high) {
        int* values = values_of(data);
        int pivot = values[low + (high - low) / 2];
        int i = low;
        int j = high;
        while (true) {
            while (i < high && values[i] < pivot) {
                i++;
            }
            while (j > low && values[j] > pivot) {
                j--;
            }
            if (i >= j) {
                return j;
            }
            int temp = values[i];
            values[i] = values[j];
            values[j] = temp;
            i++;
            j--;
        }
    }

    /* Recurre sobre la partición menor e itera la mayor: la pila queda acotada
     * por O(log n) aunque la partición sea muy desequilibrada. */
    private void quick_sort_range(GLib.Array<int> data, int low, int high) {
        int lo = low;
        int hi = high;
        while (lo < hi) {
            int p = partition(data, lo, hi);
            if (p - lo < hi - p - 1) {
                quick_sort_range(data, lo, p);
                lo = p + 1;
            } else {
                quick_sort_range(data, p + 1, hi);
                hi = p;
            }
        }
    }

    public unowned GLib.Array<int>? quick_sort(GLib.Array<int>? arr) {
        if (arr == null) {
            return null;
        }
        if (arr.length > 1) {
            quick_sort_range(arr, 0, (int) arr.length - 1);
        }
        return arr;
    }

    /* --- Merge Sort ------------------------------------------------------ */

    /* Fusión manual estable: en caso de empate gana la cabeza izquierda. */
    private int[] merge_lists(int[] left, int[] right) {
        int[] result = new int[left.length + right.length];
        int i = 0;
        int j = 0;
        int k = 0;
        while (i < left.length && j < right.length) {
            if (left[i] <= right[j]) {
                result[k] = left[i];
                i++;
            } else {
                result[k] = right[j];
                j++;
            }
            k++;
        }
        while (i < left.length) {
            result[k] = left[i];
            i++;
            k++;
        }
        while (j < right.length) {
            result[k] = right[j];
            j++;
            k++;
        }
        return result;
    }

    private int[] merge_sort_values(int[] values) {
        int n = values.length;
        if (n <= 1) {
            int[] single = new int[n];
            for (int i = 0; i < n; i++) {
                single[i] = values[i];
            }
            return single;
        }
        int mid = n / 2;
        int[] left = new int[mid];
        for (int i = 0; i < mid; i++) {
            left[i] = values[i];
        }
        int[] right = new int[n - mid];
        for (int i = 0; i < n - mid; i++) {
            right[i] = values[mid + i];
        }
        return merge_lists(merge_sort_values(left), merge_sort_values(right));
    }

    public GLib.Array<int>? merge_sort(GLib.Array<int>? arr) {
        if (arr == null) {
            return null;
        }
        int n = (int) arr.length;
        int* values = values_of(arr);
        int[] input = new int[n];
        for (int i = 0; i < n; i++) {
            input[i] = values[i];
        }
        int[] sorted = merge_sort_values(input);
        GLib.Array<int> result = new GLib.Array<int>();
        for (int i = 0; i < sorted.length; i++) {
            int value = sorted[i];
            result.append_val(value);
        }
        return result;
    }

    /* --- Heap Sort ------------------------------------------------------- */

    /* Restaura el max-heap sobre el prefijo [0, n) descendiendo desde `root`.
     * Precondición: 0 <= root < n <= arr.length. */
    private void sift_down_range(GLib.Array<int> arr, int n, int root) {
        int* values = values_of(arr);
        int half = n / 2;
        int current = root;
        while (current < half) {
            int largest = current;
            int left = 2 * current + 1;
            int right = left + 1;
            if (values[left] > values[largest]) {
                largest = left;
            }
            if (right < n && values[right] > values[largest]) {
                largest = right;
            }
            if (largest == current) {
                break;
            }
            int temp = values[current];
            values[current] = values[largest];
            values[largest] = temp;
            current = largest;
        }
    }

    /* Construcción bottom-up del max-heap plano: O(n). */
    private void heap_build_range(GLib.Array<int> arr, int n) {
        int i = n / 2;
        while (i > 0) {
            i--;
            sift_down_range(arr, n, i);
        }
    }

    public unowned GLib.Array<int>? heap_sort(GLib.Array<int>? arr) {
        if (arr == null) {
            return null;
        }
        int n = (int) arr.length;
        if (n > 1) {
            heap_build_range(arr, n);
            int last = n - 1;
            while (last > 0) {
                swap_values(arr, 0, last);
                sift_down_range(arr, last, 0);
                last--;
            }
        }
        return arr;
    }

    /* --- Árbol rojo-negro LLRB (2-3) ------------------------------------- */

    private bool is_red(TestSupport.RedBlackNode? node) {
        return node != null && node.is_red;
    }

    /* Rotación izquierda: el hijo derecho asciende, hereda el color del nodo
     * que baja y el que baja queda rojo. */
    private TestSupport.RedBlackNode rotate_left(TestSupport.RedBlackNode node) {
        TestSupport.RedBlackNode? child = node.right;
        if (child == null) {
            return node;
        }
        node.right = child.left;
        child.left = node;
        child.is_red = node.is_red;
        node.is_red = true;
        return child;
    }

    private TestSupport.RedBlackNode rotate_right(TestSupport.RedBlackNode node) {
        TestSupport.RedBlackNode? child = node.left;
        if (child == null) {
            return node;
        }
        node.left = child.right;
        child.right = node;
        child.is_red = node.is_red;
        node.is_red = true;
        return child;
    }

    private void flip_colors(TestSupport.RedBlackNode node) {
        node.is_red = !node.is_red;
        TestSupport.RedBlackNode? left = node.left;
        if (left != null) {
            left.is_red = !left.is_red;
        }
        TestSupport.RedBlackNode? right = node.right;
        if (right != null) {
            right.is_red = !right.is_red;
        }
    }

    /* Inserción LLRB 2-3 de referencia, sin enlaces al padre. Devuelve la raíz
     * del subárbol, que puede quedar roja: ennegrecerla es tarea de rb_insert. */
    private TestSupport.RedBlackNode insert_node(TestSupport.RedBlackNode? node, int value) {
        if (node == null) {
            return new TestSupport.RedBlackNode(value);
        }
        TestSupport.RedBlackNode root = node;
        if (value < root.key) {
            root.left = insert_node(root.left, value);
        } else if (value > root.key) {
            root.right = insert_node(root.right, value);
        } else {
            root.count = root.count + 1;
        }
        if (is_red(root.right) && !is_red(root.left)) {
            root = rotate_left(root);
        }
        if (is_red(root.left)) {
            TestSupport.RedBlackNode? left = root.left;
            if (left != null && is_red(left.left)) {
                root = rotate_right(root);
            }
        }
        if (is_red(root.left) && is_red(root.right)) {
            flip_colors(root);
        }
        return root;
    }

    /* Emisión in-order: cada clave se emite `count` veces. */
    private void append_in_order(TestSupport.RedBlackNode? node, GLib.Array<int> result) {
        if (node == null) {
            return;
        }
        append_in_order(node.left, result);
        for (int i = 0; i < node.count; i++) {
            int value = node.key;
            result.append_val(value);
        }
        append_in_order(node.right, result);
    }

    public GLib.Array<int>? red_black_tree_sort(GLib.Array<int>? arr) {
        if (arr == null) {
            return null;
        }
        TestSupport.RedBlackTree tree = new TestSupport.RedBlackTree();
        int n = (int) arr.length;
        int* values = values_of(arr);
        for (int i = 0; i < n; i++) {
            TestSupport.rb_insert(tree, values[i]);
        }
        return TestSupport.rb_to_sequence(tree);
    }

    namespace TestSupport {
        public class RedBlackNode {
            public int key { get; internal set; }
            public int count { get; internal set; }
            public bool is_red { get; internal set; }
            public RedBlackNode? left { get; internal set; }
            public RedBlackNode? right { get; internal set; }

            internal RedBlackNode(int value) {
                this.key = value;
                this.count = 1;
                this.is_red = true;
                this.left = null;
                this.right = null;
            }
        }

        public class RedBlackTree {
            public RedBlackNode? root { get; internal set; }

            internal RedBlackTree() {
                this.root = null;
            }
        }

        public unowned GLib.Array<int>? heap_build(GLib.Array<int>? arr) {
            if (arr == null) {
                return null;
            }
            heap_build_range(arr, (int) arr.length);
            return arr;
        }

        public unowned GLib.Array<int>? sift_down(GLib.Array<int>? arr, int n, int root) {
            if (arr == null) {
                return null;
            }
            if (n < 0 || n > (int) arr.length || root < 0 || root >= n) {
                return null;
            }
            sift_down_range(arr, n, root);
            return arr;
        }

        public RedBlackTree? rb_empty() {
            return new RedBlackTree();
        }

        public unowned RedBlackTree? rb_insert(RedBlackTree? tree, int value) {
            if (tree == null) {
                return null;
            }
            tree.root = insert_node(tree.root, value);
            RedBlackNode? root = tree.root;
            if (root != null) {
                root.is_red = false;
            }
            return tree;
        }

        public GLib.Array<int>? rb_to_sequence(RedBlackTree? tree) {
            if (tree == null) {
                return null;
            }
            GLib.Array<int> result = new GLib.Array<int>();
            append_in_order(tree.root, result);
            return result;
        }
    }
}
