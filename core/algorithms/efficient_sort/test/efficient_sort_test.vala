using EfficientSort;

private delegate GLib.Array<int>? SortFunction(GLib.Array<int>? arr);

private GLib.Array<int> make_array(int[] values) {
    GLib.Array<int> arr = new GLib.Array<int>();
    foreach (int value in values) {
        arr.append_val(value);
    }
    return arr;
}

// En Vala 0.56.16 el campo `data` de GLib.Array<G> se traduce a `gpointer*`
// cuando G es un tipo por valor, así que `arr.data[i] = v` escribe en el
// desplazamiento de un puntero y no en el del int. El puntero tipado escribe en
// el elemento correcto.
private void put(GLib.Array<int> arr, uint index, int value) {
    int* raw = (int*) arr.data;
    raw[index] = value;
}

private string describe(GLib.Array<int>? arr) {
    if (arr == null) {
        return "absent";
    }
    string text = "[";
    for (uint i = 0; i < arr.length; i++) {
        text += (i == 0 ? "" : ", ") + arr.index(i).to_string();
    }
    return text + "]";
}

private void expect_sequence(string case_name, string subject, GLib.Array<int>? actual,
                             int[] expected) {
    Test.message("%s should equal %s in %s; got %s", subject, describe(make_array(expected)),
                 case_name, describe(actual));
    assert(actual != null);
    assert(actual.length == expected.length);
    for (int i = 0; i < expected.length; i++) {
        assert(actual.index(i) == expected[i]);
    }
}

private void expect_present(string case_name, string subject, GLib.Array<int>? actual) {
    Test.message("%s should be present in %s", subject, case_name);
    assert(actual != null);
}

private void expect_absent(string case_name, string subject, GLib.Array<int>? actual) {
    Test.message("%s should be absent in %s; got %s", subject, case_name, describe(actual));
    assert(actual == null);
}

private void expect_int(string case_name, string subject, int actual, int expected) {
    Test.message("%s should equal %d in %s; got %d", subject, expected, case_name, actual);
    assert(actual == expected);
}

private void expect_bool(string case_name, string subject, bool actual, bool expected) {
    Test.message("%s should be %s in %s; got %s", subject, expected.to_string(), case_name,
                 actual.to_string());
    assert(actual == expected);
}

// Each call works on a fresh copy of the fixture, so no case shares state.
private void check_sort(string case_name, string subject, SortFunction sort, bool in_place,
                        int[] standard_input, int[] standard_output) {
    GLib.Array<int> input = make_array(standard_input);
    GLib.Array<int>? output = sort(input);

    expect_sequence(case_name, subject + " output", output, standard_output);
    if (in_place) {
        expect_bool(case_name, subject + " output identity", output == input, true);
    } else {
        expect_bool(case_name, subject + " output is a new container", output == input, false);
        expect_sequence(case_name, subject + " input preserved", input, standard_input);
    }
}

private void run_sort_cases(string subject, SortFunction sort, bool in_place) {
    int[] unordered_input = { 12, 11, 13, 5, 6, 7 };
    int[] unordered_output = { 5, 6, 7, 11, 12, 13 };
    int[] duplicates_input = { 4, 10, 3, 5, 1, 4 };
    int[] duplicates_output = { 1, 3, 4, 4, 5, 10 };
    int[] all_equal_input = { 5, 5, 5 };
    int[] all_equal_output = { 5, 5, 5 };
    int[] ascending_input = { 1, 2, 3, 4, 5 };
    int[] ascending_output = { 1, 2, 3, 4, 5 };
    int[] reverse_input = { 9, 8, 7, 6, 5, 4 };
    int[] reverse_output = { 4, 5, 6, 7, 8, 9 };
    int[] odd_input = { 3, 1, 2 };
    int[] odd_output = { 1, 2, 3 };
    int[] even_input = { 4, 2, 1, 3 };
    int[] even_output = { 1, 2, 3, 4 };
    int[] negatives_input = { 0, -5, 7, -2, 3 };
    int[] negatives_output = { -5, -2, 0, 3, 7 };
    int[] two_unordered_input = { 2, 1 };
    int[] two_unordered_output = { 1, 2 };
    int[] two_ordered_input = { 1, 2 };
    int[] two_ordered_output = { 1, 2 };
    int[] two_equal_input = { 1, 1 };
    int[] two_equal_output = { 1, 1 };
    int[] repeated_negatives_input = { -1, 0, -1 };
    int[] repeated_negatives_output = { -1, -1, 0 };
    int[] single_input = { 1 };
    int[] single_output = { 1 };
    int[] empty_input = {};
    int[] empty_output = {};

    check_sort("unordered-sequence", subject, sort, in_place, unordered_input, unordered_output);
    check_sort("sequence-with-duplicates", subject, sort, in_place, duplicates_input,
               duplicates_output);
    check_sort("all-equal", subject, sort, in_place, all_equal_input, all_equal_output);
    check_sort("ascending", subject, sort, in_place, ascending_input, ascending_output);
    check_sort("reverse-ordered-sequence", subject, sort, in_place, reverse_input,
               reverse_output);
    check_sort("odd-and-even-sized-sequences/odd", subject, sort, in_place, odd_input,
               odd_output);
    check_sort("odd-and-even-sized-sequences/even", subject, sort, in_place, even_input,
               even_output);
    check_sort("sequence-with-negatives", subject, sort, in_place, negatives_input,
               negatives_output);
    check_sort("two-elements/unordered", subject, sort, in_place, two_unordered_input,
               two_unordered_output);
    check_sort("two-elements/ordered", subject, sort, in_place, two_ordered_input,
               two_ordered_output);
    check_sort("two-elements/equal", subject, sort, in_place, two_equal_input,
               two_equal_output);
    check_sort("repeated-negatives", subject, sort, in_place, repeated_negatives_input,
               repeated_negatives_output);
    check_sort("single-element-and-empty/single", subject, sort, in_place, single_input,
               single_output);
    check_sort("single-element-and-empty/empty", subject, sort, in_place, empty_input,
               empty_output);
}

private void run_absent_cases(string subject, SortFunction sort) {
    int[] empty_input = {};
    int[] zero_input = { 0 };
    int[] minus_one_input = { -1 };
    int[] zero_output = { 0 };
    int[] minus_one_output = { -1 };
    int[] empty_output = {};

    expect_absent("absent-input", subject + " on absent", sort(null));
    expect_sequence("absent-distinct-from-empty", subject + " on []", sort(make_array(empty_input)),
                    empty_output);
    expect_sequence("absent-distinct-from-zero", subject + " on [0]", sort(make_array(zero_input)),
                    zero_output);
    expect_sequence("absent-distinct-from-minus-one", subject + " on [-1]",
                    sort(make_array(minus_one_input)), minus_one_output);
    expect_present("absent-distinct-from-empty", subject + " on []", sort(make_array(empty_input)));
}

private void test_quick_sort() {
    run_sort_cases("quick_sort", (a) => EfficientSort.quick_sort(a), true);
}

private void test_merge_sort() {
    run_sort_cases("merge_sort", (a) => EfficientSort.merge_sort(a), false);
}

private void test_heap_sort() {
    run_sort_cases("heap_sort", (a) => EfficientSort.heap_sort(a), true);
}

private void test_red_black_tree_sort() {
    run_sort_cases("red_black_tree_sort", (a) => EfficientSort.red_black_tree_sort(a), false);
}

private void test_absent_inputs() {
    run_absent_cases("quick_sort", (a) => EfficientSort.quick_sort(a));
    run_absent_cases("merge_sort", (a) => EfficientSort.merge_sort(a));
    run_absent_cases("heap_sort", (a) => EfficientSort.heap_sort(a));
    run_absent_cases("red_black_tree_sort", (a) => EfficientSort.red_black_tree_sort(a));
}

private void expect_heap(string case_name, GLib.Array<int> arr, int active) {
    for (int parent = 0; parent < active; parent++) {
        int left = 2 * parent + 1;
        int right = left + 1;
        if (left < active) {
            expect_bool(case_name, "heap parent >= left child", arr.index(parent) >= arr.index(left),
                        true);
        }
        if (right < active) {
            expect_bool(case_name, "heap parent >= right child",
                        arr.index(parent) >= arr.index(right), true);
        }
    }
}

private void expect_heap_partition(string case_name, GLib.Array<int> arr, int active) {
    for (int i = active; i + 1 < (int) arr.length; i++) {
        expect_bool(case_name, "heap suffix sorted", arr.index(i) <= arr.index(i + 1), true);
    }
    if (active > 0 && active < (int) arr.length) {
        int prefix_max = arr.index(0);
        expect_bool(case_name, "heap prefix <= suffix", prefix_max <= arr.index(active), true);
    }
}

private void check_heap_steps(string case_name, int[] standard_input, int[] standard_output) {
    GLib.Array<int> arr = make_array(standard_input);
    int size = standard_input.length;

    unowned GLib.Array<int>? built = TestSupport.heap_build(arr);
    expect_present(case_name, "heap_build", built);
    expect_int(case_name, "heap_build length", (int) built.length, size);
    expect_heap(case_name, built, size);

    for (int active = size - 1; active >= 1; active--) {
        int top = built.index(0);
        put(built, 0, built.index(active));
        put(built, (uint) active, top);
        unowned GLib.Array<int>? stepped = TestSupport.sift_down(built, active, 0);
        expect_present(case_name, "sift_down", stepped);
        expect_heap(case_name, stepped, active);
        expect_heap_partition(case_name, stepped, active);
    }
    expect_sequence(case_name, "heap after all extractions", arr, standard_output);
}

private void test_heap_properties() {
    int[] odd_input = { 3, 1, 2 };
    int[] odd_output = { 1, 2, 3 };
    int[] even_input = { 4, 2, 1, 3 };
    int[] even_output = { 1, 2, 3, 4 };
    int[] left_only_input = { 2, 1, 3, 5, 4, 0 };
    int[] left_only_output = { 0, 1, 2, 3, 4, 5 };
    int[] duplicates_input = { 4, 10, 3, 5, 1, 4 };
    int[] duplicates_output = { 1, 3, 4, 4, 5, 10 };

    check_heap_steps("heap-odd-size", odd_input, odd_output);
    check_heap_steps("heap-even-size", even_input, even_output);
    check_heap_steps("heap-left-child-only", left_only_input, left_only_output);
    check_heap_steps("heap-duplicates", duplicates_input, duplicates_output);

    expect_absent("heap-absent", "heap_build on absent", TestSupport.heap_build(null));
    expect_absent("heap-absent", "sift_down on absent", TestSupport.sift_down(null, 0, 0));
}

// Returns the black height of the subtree and adds its counts to total_count.
private int check_node(string case_name, TestSupport.RedBlackNode? node, bool has_low, int low,
                       bool has_high, int high, bool parent_red, ref int total_count) {
    if (node == null) {
        return 1;
    }
    if (has_low) {
        expect_bool(case_name, "key above ancestor lower bound", node.key > low, true);
    }
    if (has_high) {
        expect_bool(case_name, "key below ancestor upper bound", node.key < high, true);
    }
    expect_bool(case_name, "count positive", node.count > 0, true);
    expect_bool(case_name, "no red-red link", parent_red && node.is_red, false);
    expect_bool(case_name, "no red right link", node.right != null && node.right.is_red, false);
    total_count += node.count;

    int left_height = check_node(case_name, node.left, has_low, low, true, node.key, node.is_red,
                                 ref total_count);
    int right_height = check_node(case_name, node.right, true, node.key, has_high, high,
                                  node.is_red, ref total_count);
    expect_int(case_name, "black height of right subtree", right_height, left_height);
    return left_height + (node.is_red ? 0 : 1);
}

private void check_tree(string case_name, TestSupport.RedBlackTree? tree, int inserted) {
    expect_bool(case_name, "tree present", tree != null, true);
    int total_count = 0;
    if (tree.root != null) {
        expect_bool(case_name, "root black", tree.root.is_red, false);
    }
    check_node(case_name, tree.root, false, 0, false, 0, false, ref total_count);
    expect_int(case_name, "sum of counts", total_count, inserted);
}

private void check_tree_insertions(string case_name, int[] standard_input,
                                   int[] standard_output) {
    TestSupport.RedBlackTree? tree = TestSupport.rb_empty();
    expect_bool(case_name, "rb_empty present", tree != null, true);
    expect_bool(case_name, "rb_empty root absent", tree.root == null, true);

    for (int i = 0; i < standard_input.length; i++) {
        unowned TestSupport.RedBlackTree? updated = TestSupport.rb_insert(tree, standard_input[i]);
        expect_bool(case_name, "rb_insert present", updated != null, true);
        check_tree(case_name, updated, i + 1);
    }
    expect_sequence(case_name, "rb_to_sequence", TestSupport.rb_to_sequence(tree),
                    standard_output);
}

private void test_red_black_tree_invariants() {
    int[] left_rotation_input = { 1, 2 };
    int[] left_rotation_output = { 1, 2 };
    int[] right_rotation_input = { 3, 2, 1 };
    int[] right_rotation_output = { 1, 2, 3 };
    int[] combined_input = { 3, 1, 2 };
    int[] combined_output = { 1, 2, 3 };
    int[] propagation_input = { 1, 2, 3, 4, 5, 6, 7 };
    int[] propagation_output = { 1, 2, 3, 4, 5, 6, 7 };
    int[] reverse_input = { 7, 6, 5, 4, 3, 2, 1 };
    int[] reverse_output = { 1, 2, 3, 4, 5, 6, 7 };
    int[] counts_input = { 2, 2, 1, 3, 2 };
    int[] counts_output = { 1, 2, 2, 2, 3 };

    check_tree_insertions("left-rotation", left_rotation_input, left_rotation_output);
    check_tree_insertions("right-rotation-and-colors", right_rotation_input,
                          right_rotation_output);
    check_tree_insertions("combined-rotations", combined_input, combined_output);
    check_tree_insertions("propagation", propagation_input, propagation_output);
    check_tree_insertions("propagation-reversed", reverse_input, reverse_output);
    check_tree_insertions("counts-with-duplicates", counts_input, counts_output);

    TestSupport.RedBlackTree? empty_tree = TestSupport.rb_empty();
    int[] empty_output = {};
    expect_sequence("empty-tree", "rb_to_sequence on empty tree",
                    TestSupport.rb_to_sequence(empty_tree), empty_output);
    expect_absent("tree-absent", "rb_to_sequence on absent", TestSupport.rb_to_sequence(null));
}

public int main(string[] args) {
    Test.init(ref args);
    Test.add_func("/efficient_sort/quick_sort", test_quick_sort);
    Test.add_func("/efficient_sort/merge_sort", test_merge_sort);
    Test.add_func("/efficient_sort/heap_sort", test_heap_sort);
    Test.add_func("/efficient_sort/red_black_tree_sort", test_red_black_tree_sort);
    Test.add_func("/efficient_sort/absent_inputs", test_absent_inputs);
    Test.add_func("/efficient_sort/inspection/heap", test_heap_properties);
    Test.add_func("/efficient_sort/inspection/red_black_tree", test_red_black_tree_invariants);

    return Test.run();
}
