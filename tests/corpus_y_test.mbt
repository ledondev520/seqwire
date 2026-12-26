// Test data (c) 2016 Nicolas Seriot, MIT. See LICENSE.JSONTestSuite.

///|
test "y_array_arraysWithSpaces" {
  assert_true(@seqwire.validate(b"[[]   ]") is Ok(_))
}

///|
test "y_array_empty-string" {
  assert_true(@seqwire.validate(b"[\"\"]") is Ok(_))
}

///|
test "y_array_empty" {
  assert_true(@seqwire.validate(b"[]") is Ok(_))
}

///|
test "y_array_ending_with_newline" {
  assert_true(@seqwire.validate(b"[\"a\"]") is Ok(_))
}

///|
test "y_array_false" {
  assert_true(@seqwire.validate(b"[false]") is Ok(_))
}

///|
test "y_array_heterogeneous" {
  assert_true(@seqwire.validate(b"[null, 1, \"1\", {}]") is Ok(_))
}

///|
test "y_array_null" {
  assert_true(@seqwire.validate(b"[null]") is Ok(_))
}

///|
test "y_array_with_1_and_newline" {
  assert_true(@seqwire.validate(b"[1\x0a]") is Ok(_))
}

///|
test "y_array_with_leading_space" {
  assert_true(@seqwire.validate(b" [1]") is Ok(_))
}

///|
test "y_array_with_several_null" {
  assert_true(@seqwire.validate(b"[1,null,null,null,2]") is Ok(_))
}

///|
test "y_array_with_trailing_space" {
  assert_true(@seqwire.validate(b"[2] ") is Ok(_))
}

///|
test "y_number" {
  assert_true(@seqwire.validate(b"[123e65]") is Ok(_))
}

///|
test "y_number_0e+1" {
  assert_true(@seqwire.validate(b"[0e+1]") is Ok(_))
}

///|
test "y_number_0e1" {
  assert_true(@seqwire.validate(b"[0e1]") is Ok(_))
}

///|
test "y_number_after_space" {
  assert_true(@seqwire.validate(b"[ 4]") is Ok(_))
}

///|
test "y_number_double_close_to_zero" {
  assert_true(
    @seqwire.validate(
      b"[-0.000000000000000000000000000000000000000000000000000000000000000000000000000001]\x0a",
    )
    is Ok(_),
  )
}

///|
test "y_number_int_with_exp" {
  assert_true(@seqwire.validate(b"[20e1]") is Ok(_))
}

///|
test "y_number_minus_zero" {
  assert_true(@seqwire.validate(b"[-0]") is Ok(_))
}

///|
test "y_number_negative_int" {
  assert_true(@seqwire.validate(b"[-123]") is Ok(_))
}

///|
test "y_number_negative_one" {
  assert_true(@seqwire.validate(b"[-1]") is Ok(_))
}

///|
test "y_number_negative_zero" {
  assert_true(@seqwire.validate(b"[-0]") is Ok(_))
}

///|
test "y_number_real_capital_e" {
  assert_true(@seqwire.validate(b"[1E22]") is Ok(_))
}

///|
test "y_number_real_capital_e_neg_exp" {
  assert_true(@seqwire.validate(b"[1E-2]") is Ok(_))
}

///|
test "y_number_real_capital_e_pos_exp" {
  assert_true(@seqwire.validate(b"[1E+2]") is Ok(_))
}

///|
test "y_number_real_exponent" {
  assert_true(@seqwire.validate(b"[123e45]") is Ok(_))
}

///|
test "y_number_real_fraction_exponent" {
  assert_true(@seqwire.validate(b"[123.456e78]") is Ok(_))
}

///|
test "y_number_real_neg_exp" {
  assert_true(@seqwire.validate(b"[1e-2]") is Ok(_))
}

///|
test "y_number_real_pos_exponent" {
  assert_true(@seqwire.validate(b"[1e+2]") is Ok(_))
}

///|
test "y_number_simple_int" {
  assert_true(@seqwire.validate(b"[123]") is Ok(_))
}

///|
test "y_number_simple_real" {
  assert_true(@seqwire.validate(b"[123.456789]") is Ok(_))
}

///|
test "y_object" {
  assert_true(@seqwire.validate(b"{\"asd\":\"sdf\", \"dfg\":\"fgh\"}") is Ok(_))
}

///|
test "y_object_basic" {
  assert_true(@seqwire.validate(b"{\"asd\":\"sdf\"}") is Ok(_))
}

///|
test "y_object_duplicated_key" {
  assert_true(@seqwire.validate(b"{\"a\":\"b\",\"a\":\"c\"}") is Ok(_))
}

///|
test "y_object_duplicated_key_and_value" {
  assert_true(@seqwire.validate(b"{\"a\":\"b\",\"a\":\"b\"}") is Ok(_))
}

///|
test "y_object_empty" {
  assert_true(@seqwire.validate(b"{}") is Ok(_))
}

///|
test "y_object_empty_key" {
  assert_true(@seqwire.validate(b"{\"\":0}") is Ok(_))
}

///|
test "y_object_escaped_null_in_key" {
  assert_true(@seqwire.validate(b"{\"foo\\u0000bar\": 42}") is Ok(_))
}

///|
test "y_object_extreme_numbers" {
  assert_true(
    @seqwire.validate(b"{ \"min\": -1.0e+28, \"max\": 1.0e+28 }") is Ok(_),
  )
}

///|
test "y_object_long_strings" {
  assert_true(
    @seqwire.validate(
      b"{\"x\":[{\"id\": \"xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx\"}], \"id\": \"xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx\"}",
    )
    is Ok(_),
  )
}

///|
test "y_object_simple" {
  assert_true(@seqwire.validate(b"{\"a\":[]}") is Ok(_))
}

///|
test "y_object_string_unicode" {
  assert_true(
    @seqwire.validate(
      b"{\"title\":\"\\u041f\\u043e\\u043b\\u0442\\u043e\\u0440\\u0430 \\u0417\\u0435\\u043c\\u043b\\u0435\\u043a\\u043e\\u043f\\u0430\" }",
    )
    is Ok(_),
  )
}

///|
test "y_object_with_newlines" {
  assert_true(@seqwire.validate(b"{\x0a\"a\": \"b\"\x0a}") is Ok(_))
}

///|
test "y_string_1_2_3_bytes_UTF-8_sequences" {
  assert_true(@seqwire.validate(b"[\"\\u0060\\u012a\\u12AB\"]") is Ok(_))
}

///|
test "y_string_accepted_surrogate_pair" {
  assert_true(@seqwire.validate(b"[\"\\uD801\\udc37\"]") is Ok(_))
}

///|
test "y_string_accepted_surrogate_pairs" {
  assert_true(@seqwire.validate(b"[\"\\ud83d\\ude39\\ud83d\\udc8d\"]") is Ok(_))
}

///|
test "y_string_allowed_escapes" {
  assert_true(@seqwire.validate(b"[\"\\\"\\\\\\/\\b\\f\\n\\r\\t\"]") is Ok(_))
}

///|
test "y_string_backslash_and_u_escaped_zero" {
  assert_true(@seqwire.validate(b"[\"\\\\u0000\"]") is Ok(_))
}

///|
test "y_string_backslash_doublequotes" {
  assert_true(@seqwire.validate(b"[\"\\\"\"]") is Ok(_))
}

///|
test "y_string_comments" {
  assert_true(@seqwire.validate(b"[\"a/*b*/c/*d//e\"]") is Ok(_))
}

///|
test "y_string_double_escape_a" {
  assert_true(@seqwire.validate(b"[\"\\\\a\"]") is Ok(_))
}

///|
test "y_string_double_escape_n" {
  assert_true(@seqwire.validate(b"[\"\\\\n\"]") is Ok(_))
}

///|
test "y_string_escaped_control_character" {
  assert_true(@seqwire.validate(b"[\"\\u0012\"]") is Ok(_))
}

///|
test "y_string_escaped_noncharacter" {
  assert_true(@seqwire.validate(b"[\"\\uFFFF\"]") is Ok(_))
}

///|
test "y_string_in_array" {
  assert_true(@seqwire.validate(b"[\"asd\"]") is Ok(_))
}

///|
test "y_string_in_array_with_leading_space" {
  assert_true(@seqwire.validate(b"[ \"asd\"]") is Ok(_))
}

///|
test "y_string_last_surrogates_1_and_2" {
  assert_true(@seqwire.validate(b"[\"\\uDBFF\\uDFFF\"]") is Ok(_))
}

///|
test "y_string_nbsp_uescaped" {
  assert_true(@seqwire.validate(b"[\"new\\u00A0line\"]") is Ok(_))
}

///|
test "y_string_nonCharacterInUTF-8_U+10FFFF" {
  assert_true(@seqwire.validate(b"[\"\xf4\x8f\xbf\xbf\"]") is Ok(_))
}

///|
test "y_string_nonCharacterInUTF-8_U+FFFF" {
  assert_true(@seqwire.validate(b"[\"\xef\xbf\xbf\"]") is Ok(_))
}

///|
test "y_string_null_escape" {
  assert_true(@seqwire.validate(b"[\"\\u0000\"]") is Ok(_))
}

///|
test "y_string_one-byte-utf-8" {
  assert_true(@seqwire.validate(b"[\"\\u002c\"]") is Ok(_))
}

///|
test "y_string_pi" {
  assert_true(@seqwire.validate(b"[\"\xcf\x80\"]") is Ok(_))
}

///|
test "y_string_reservedCharacterInUTF-8_U+1BFFF" {
  assert_true(@seqwire.validate(b"[\"\xf0\x9b\xbf\xbf\"]") is Ok(_))
}

///|
test "y_string_simple_ascii" {
  assert_true(@seqwire.validate(b"[\"asd \"]") is Ok(_))
}

///|
test "y_string_space" {
  assert_true(@seqwire.validate(b"\" \"") is Ok(_))
}

///|
test "y_string_surrogates_U+1D11E_MUSICAL_SYMBOL_G_CLEF" {
  assert_true(@seqwire.validate(b"[\"\\uD834\\uDd1e\"]") is Ok(_))
}

///|
test "y_string_three-byte-utf-8" {
  assert_true(@seqwire.validate(b"[\"\\u0821\"]") is Ok(_))
}

///|
test "y_string_two-byte-utf-8" {
  assert_true(@seqwire.validate(b"[\"\\u0123\"]") is Ok(_))
}

///|
test "y_string_u+2028_line_sep" {
  assert_true(@seqwire.validate(b"[\"\xe2\x80\xa8\"]") is Ok(_))
}

///|
test "y_string_u+2029_par_sep" {
  assert_true(@seqwire.validate(b"[\"\xe2\x80\xa9\"]") is Ok(_))
}

///|
test "y_string_uEscape" {
  assert_true(@seqwire.validate(b"[\"\\u0061\\u30af\\u30EA\\u30b9\"]") is Ok(_))
}

///|
test "y_string_uescaped_newline" {
  assert_true(@seqwire.validate(b"[\"new\\u000Aline\"]") is Ok(_))
}

///|
test "y_string_unescaped_char_delete" {
  assert_true(@seqwire.validate(b"[\"\x7f\"]") is Ok(_))
}

///|
test "y_string_unicode" {
  assert_true(@seqwire.validate(b"[\"\\uA66D\"]") is Ok(_))
}

///|
test "y_string_unicodeEscapedBackslash" {
  assert_true(@seqwire.validate(b"[\"\\u005C\"]") is Ok(_))
}

///|
test "y_string_unicode_2" {
  assert_true(
    @seqwire.validate(b"[\"\xe2\x8d\x82\xe3\x88\xb4\xe2\x8d\x82\"]") is Ok(_),
  )
}

///|
test "y_string_unicode_U+10FFFE_nonchar" {
  assert_true(@seqwire.validate(b"[\"\\uDBFF\\uDFFE\"]") is Ok(_))
}

///|
test "y_string_unicode_U+1FFFE_nonchar" {
  assert_true(@seqwire.validate(b"[\"\\uD83F\\uDFFE\"]") is Ok(_))
}

///|
test "y_string_unicode_U+200B_ZERO_WIDTH_SPACE" {
  assert_true(@seqwire.validate(b"[\"\\u200B\"]") is Ok(_))
}

///|
test "y_string_unicode_U+2064_invisible_plus" {
  assert_true(@seqwire.validate(b"[\"\\u2064\"]") is Ok(_))
}

///|
test "y_string_unicode_U+FDD0_nonchar" {
  assert_true(@seqwire.validate(b"[\"\\uFDD0\"]") is Ok(_))
}

///|
test "y_string_unicode_U+FFFE_nonchar" {
  assert_true(@seqwire.validate(b"[\"\\uFFFE\"]") is Ok(_))
}

///|
test "y_string_unicode_escaped_double_quote" {
  assert_true(@seqwire.validate(b"[\"\\u0022\"]") is Ok(_))
}

///|
test "y_string_utf8" {
  assert_true(@seqwire.validate(b"[\"\xe2\x82\xac\xf0\x9d\x84\x9e\"]") is Ok(_))
}

///|
test "y_string_with_del_character" {
  assert_true(@seqwire.validate(b"[\"a\x7fa\"]") is Ok(_))
}

///|
test "y_structure_lonely_false" {
  assert_true(@seqwire.validate(b"false") is Ok(_))
}

///|
test "y_structure_lonely_int" {
  assert_true(@seqwire.validate(b"42") is Ok(_))
}

///|
test "y_structure_lonely_negative_real" {
  assert_true(@seqwire.validate(b"-0.1") is Ok(_))
}

///|
test "y_structure_lonely_null" {
  assert_true(@seqwire.validate(b"null") is Ok(_))
}

///|
test "y_structure_lonely_string" {
  assert_true(@seqwire.validate(b"\"asd\"") is Ok(_))
}

///|
test "y_structure_lonely_true" {
  assert_true(@seqwire.validate(b"true") is Ok(_))
}

///|
test "y_structure_string_empty" {
  assert_true(@seqwire.validate(b"\"\"") is Ok(_))
}

///|
test "y_structure_trailing_newline" {
  assert_true(@seqwire.validate(b"[\"a\"]\x0a") is Ok(_))
}

///|
test "y_structure_true_in_array" {
  assert_true(@seqwire.validate(b"[true]") is Ok(_))
}

///|
test "y_structure_whitespace_array" {
  assert_true(@seqwire.validate(b" [] ") is Ok(_))
}
