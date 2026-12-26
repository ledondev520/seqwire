///|
test "number stops before framing whitespace" {
  assert_eq(atom_end(b"-0.070E+123 ", 0), 11)
  assert_true(ws(13) && !ws(11))
}

///|
test "Unicode pair leaves following punctuation untouched" {
  assert_eq(atom_end(b"\"\\ud83d\\ude80\",", 0), 14)
}

///|
test "literal scanner starts at supplied offset" {
  assert_eq(atom_end(b"  false]", 2), 7)
}
