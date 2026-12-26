// Test data (c) 2016 Nicolas Seriot, MIT. See LICENSE.JSONTestSuite.

///|
test "n_array_1_true_without_comma" {
  assert_true(@seqwire.validate(b"[1 true]", max_depth=100001) is Err(_))
}

///|
test "n_array_a_invalid_utf8" {
  assert_true(@seqwire.validate(b"[a\xe5]", max_depth=100001) is Err(_))
}

///|
test "n_array_colon_instead_of_comma" {
  assert_true(@seqwire.validate(b"[\"\": 1]", max_depth=100001) is Err(_))
}

///|
test "n_array_comma_after_close" {
  assert_true(@seqwire.validate(b"[\"\"],", max_depth=100001) is Err(_))
}

///|
test "n_array_comma_and_number" {
  assert_true(@seqwire.validate(b"[,1]", max_depth=100001) is Err(_))
}

///|
test "n_array_double_comma" {
  assert_true(@seqwire.validate(b"[1,,2]", max_depth=100001) is Err(_))
}

///|
test "n_array_double_extra_comma" {
  assert_true(@seqwire.validate(b"[\"x\",,]", max_depth=100001) is Err(_))
}

///|
test "n_array_extra_close" {
  assert_true(@seqwire.validate(b"[\"x\"]]", max_depth=100001) is Err(_))
}

///|
test "n_array_extra_comma" {
  assert_true(@seqwire.validate(b"[\"\",]", max_depth=100001) is Err(_))
}

///|
test "n_array_incomplete" {
  assert_true(@seqwire.validate(b"[\"x\"", max_depth=100001) is Err(_))
}

///|
test "n_array_incomplete_invalid_value" {
  assert_true(@seqwire.validate(b"[x", max_depth=100001) is Err(_))
}

///|
test "n_array_inner_array_no_comma" {
  assert_true(@seqwire.validate(b"[3[4]]", max_depth=100001) is Err(_))
}

///|
test "n_array_invalid_utf8" {
  assert_true(@seqwire.validate(b"[\xff]", max_depth=100001) is Err(_))
}

///|
test "n_array_items_separated_by_semicolon" {
  assert_true(@seqwire.validate(b"[1:2]", max_depth=100001) is Err(_))
}

///|
test "n_array_just_comma" {
  assert_true(@seqwire.validate(b"[,]", max_depth=100001) is Err(_))
}

///|
test "n_array_just_minus" {
  assert_true(@seqwire.validate(b"[-]", max_depth=100001) is Err(_))
}

///|
test "n_array_missing_value" {
  assert_true(@seqwire.validate(b"[   , \"\"]", max_depth=100001) is Err(_))
}

///|
test "n_array_newlines_unclosed" {
  assert_true(
    @seqwire.validate(b"[\"a\",\x0a4\x0a,1,", max_depth=100001) is Err(_),
  )
}

///|
test "n_array_number_and_comma" {
  assert_true(@seqwire.validate(b"[1,]", max_depth=100001) is Err(_))
}

///|
test "n_array_number_and_several_commas" {
  assert_true(@seqwire.validate(b"[1,,]", max_depth=100001) is Err(_))
}

///|
test "n_array_spaces_vertical_tab_formfeed" {
  assert_true(@seqwire.validate(b"[\"\x0ba\"\\f]", max_depth=100001) is Err(_))
}

///|
test "n_array_star_inside" {
  assert_true(@seqwire.validate(b"[*]", max_depth=100001) is Err(_))
}

///|
test "n_array_unclosed" {
  assert_true(@seqwire.validate(b"[\"\"", max_depth=100001) is Err(_))
}

///|
test "n_array_unclosed_trailing_comma" {
  assert_true(@seqwire.validate(b"[1,", max_depth=100001) is Err(_))
}

///|
test "n_array_unclosed_with_new_lines" {
  assert_true(@seqwire.validate(b"[1,\x0a1\x0a,1", max_depth=100001) is Err(_))
}

///|
test "n_array_unclosed_with_object_inside" {
  assert_true(@seqwire.validate(b"[{}", max_depth=100001) is Err(_))
}

///|
test "n_incomplete_false" {
  assert_true(@seqwire.validate(b"[fals]", max_depth=100001) is Err(_))
}

///|
test "n_incomplete_null" {
  assert_true(@seqwire.validate(b"[nul]", max_depth=100001) is Err(_))
}

///|
test "n_incomplete_true" {
  assert_true(@seqwire.validate(b"[tru]", max_depth=100001) is Err(_))
}

///|
test "n_multidigit_number_then_00" {
  assert_true(@seqwire.validate(b"123\x00", max_depth=100001) is Err(_))
}

///|
test "n_number_++" {
  assert_true(@seqwire.validate(b"[++1234]", max_depth=100001) is Err(_))
}

///|
test "n_number_+1" {
  assert_true(@seqwire.validate(b"[+1]", max_depth=100001) is Err(_))
}

///|
test "n_number_+Inf" {
  assert_true(@seqwire.validate(b"[+Inf]", max_depth=100001) is Err(_))
}

///|
test "n_number_-01" {
  assert_true(@seqwire.validate(b"[-01]", max_depth=100001) is Err(_))
}

///|
test "n_number_-1.0." {
  assert_true(@seqwire.validate(b"[-1.0.]", max_depth=100001) is Err(_))
}

///|
test "n_number_-2." {
  assert_true(@seqwire.validate(b"[-2.]", max_depth=100001) is Err(_))
}

///|
test "n_number_-NaN" {
  assert_true(@seqwire.validate(b"[-NaN]", max_depth=100001) is Err(_))
}

///|
test "n_number_.-1" {
  assert_true(@seqwire.validate(b"[.-1]", max_depth=100001) is Err(_))
}

///|
test "n_number_.2e-3" {
  assert_true(@seqwire.validate(b"[.2e-3]", max_depth=100001) is Err(_))
}

///|
test "n_number_0.1.2" {
  assert_true(@seqwire.validate(b"[0.1.2]", max_depth=100001) is Err(_))
}

///|
test "n_number_0.3e+" {
  assert_true(@seqwire.validate(b"[0.3e+]", max_depth=100001) is Err(_))
}

///|
test "n_number_0.3e" {
  assert_true(@seqwire.validate(b"[0.3e]", max_depth=100001) is Err(_))
}

///|
test "n_number_0.e1" {
  assert_true(@seqwire.validate(b"[0.e1]", max_depth=100001) is Err(_))
}

///|
test "n_number_0_capital_E+" {
  assert_true(@seqwire.validate(b"[0E+]", max_depth=100001) is Err(_))
}

///|
test "n_number_0_capital_E" {
  assert_true(@seqwire.validate(b"[0E]", max_depth=100001) is Err(_))
}

///|
test "n_number_0e+" {
  assert_true(@seqwire.validate(b"[0e+]", max_depth=100001) is Err(_))
}

///|
test "n_number_0e" {
  assert_true(@seqwire.validate(b"[0e]", max_depth=100001) is Err(_))
}

///|
test "n_number_1.0e+" {
  assert_true(@seqwire.validate(b"[1.0e+]", max_depth=100001) is Err(_))
}

///|
test "n_number_1.0e-" {
  assert_true(@seqwire.validate(b"[1.0e-]", max_depth=100001) is Err(_))
}

///|
test "n_number_1.0e" {
  assert_true(@seqwire.validate(b"[1.0e]", max_depth=100001) is Err(_))
}

///|
test "n_number_1_000" {
  assert_true(@seqwire.validate(b"[1 000.0]", max_depth=100001) is Err(_))
}

///|
test "n_number_1eE2" {
  assert_true(@seqwire.validate(b"[1eE2]", max_depth=100001) is Err(_))
}

///|
test "n_number_2.e+3" {
  assert_true(@seqwire.validate(b"[2.e+3]", max_depth=100001) is Err(_))
}

///|
test "n_number_2.e-3" {
  assert_true(@seqwire.validate(b"[2.e-3]", max_depth=100001) is Err(_))
}

///|
test "n_number_2.e3" {
  assert_true(@seqwire.validate(b"[2.e3]", max_depth=100001) is Err(_))
}

///|
test "n_number_9.e+" {
  assert_true(@seqwire.validate(b"[9.e+]", max_depth=100001) is Err(_))
}

///|
test "n_number_Inf" {
  assert_true(@seqwire.validate(b"[Inf]", max_depth=100001) is Err(_))
}

///|
test "n_number_NaN" {
  assert_true(@seqwire.validate(b"[NaN]", max_depth=100001) is Err(_))
}

///|
test "n_number_U+FF11_fullwidth_digit_one" {
  assert_true(@seqwire.validate(b"[\xef\xbc\x91]", max_depth=100001) is Err(_))
}

///|
test "n_number_expression" {
  assert_true(@seqwire.validate(b"[1+2]", max_depth=100001) is Err(_))
}

///|
test "n_number_hex_1_digit" {
  assert_true(@seqwire.validate(b"[0x1]", max_depth=100001) is Err(_))
}

///|
test "n_number_hex_2_digits" {
  assert_true(@seqwire.validate(b"[0x42]", max_depth=100001) is Err(_))
}

///|
test "n_number_infinity" {
  assert_true(@seqwire.validate(b"[Infinity]", max_depth=100001) is Err(_))
}

///|
test "n_number_invalid+-" {
  assert_true(@seqwire.validate(b"[0e+-1]", max_depth=100001) is Err(_))
}

///|
test "n_number_invalid-negative-real" {
  assert_true(@seqwire.validate(b"[-123.123foo]", max_depth=100001) is Err(_))
}

///|
test "n_number_invalid-utf-8-in-bigger-int" {
  assert_true(@seqwire.validate(b"[123\xe5]", max_depth=100001) is Err(_))
}

///|
test "n_number_invalid-utf-8-in-exponent" {
  assert_true(@seqwire.validate(b"[1e1\xe5]", max_depth=100001) is Err(_))
}

///|
test "n_number_invalid-utf-8-in-int" {
  assert_true(@seqwire.validate(b"[0\xe5]\x0a", max_depth=100001) is Err(_))
}

///|
test "n_number_minus_infinity" {
  assert_true(@seqwire.validate(b"[-Infinity]", max_depth=100001) is Err(_))
}

///|
test "n_number_minus_sign_with_trailing_garbage" {
  assert_true(@seqwire.validate(b"[-foo]", max_depth=100001) is Err(_))
}

///|
test "n_number_minus_space_1" {
  assert_true(@seqwire.validate(b"[- 1]", max_depth=100001) is Err(_))
}

///|
test "n_number_neg_int_starting_with_zero" {
  assert_true(@seqwire.validate(b"[-012]", max_depth=100001) is Err(_))
}

///|
test "n_number_neg_real_without_int_part" {
  assert_true(@seqwire.validate(b"[-.123]", max_depth=100001) is Err(_))
}

///|
test "n_number_neg_with_garbage_at_end" {
  assert_true(@seqwire.validate(b"[-1x]", max_depth=100001) is Err(_))
}

///|
test "n_number_real_garbage_after_e" {
  assert_true(@seqwire.validate(b"[1ea]", max_depth=100001) is Err(_))
}

///|
test "n_number_real_with_invalid_utf8_after_e" {
  assert_true(@seqwire.validate(b"[1e\xe5]", max_depth=100001) is Err(_))
}

///|
test "n_number_real_without_fractional_part" {
  assert_true(@seqwire.validate(b"[1.]", max_depth=100001) is Err(_))
}

///|
test "n_number_starting_with_dot" {
  assert_true(@seqwire.validate(b"[.123]", max_depth=100001) is Err(_))
}

///|
test "n_number_with_alpha" {
  assert_true(@seqwire.validate(b"[1.2a-3]", max_depth=100001) is Err(_))
}

///|
test "n_number_with_alpha_char" {
  assert_true(
    @seqwire.validate(b"[1.8011670033376514H-308]", max_depth=100001) is Err(_),
  )
}

///|
test "n_number_with_leading_zero" {
  assert_true(@seqwire.validate(b"[012]", max_depth=100001) is Err(_))
}

///|
test "n_object_bad_value" {
  assert_true(@seqwire.validate(b"[\"x\", truth]", max_depth=100001) is Err(_))
}

///|
test "n_object_bracket_key" {
  assert_true(@seqwire.validate(b"{[: \"x\"}\x0a", max_depth=100001) is Err(_))
}

///|
test "n_object_comma_instead_of_colon" {
  assert_true(@seqwire.validate(b"{\"x\", null}", max_depth=100001) is Err(_))
}

///|
test "n_object_double_colon" {
  assert_true(@seqwire.validate(b"{\"x\"::\"b\"}", max_depth=100001) is Err(_))
}

///|
test "n_object_emoji" {
  assert_true(
    @seqwire.validate(b"{\xf0\x9f\x87\xa8\xf0\x9f\x87\xad}", max_depth=100001)
    is Err(_),
  )
}

///|
test "n_object_garbage_at_end" {
  assert_true(
    @seqwire.validate(b"{\"a\":\"a\" 123}", max_depth=100001) is Err(_),
  )
}

///|
test "n_object_key_with_single_quotes" {
  assert_true(@seqwire.validate(b"{key: 'value'}", max_depth=100001) is Err(_))
}

///|
test "n_object_lone_continuation_byte_in_key_and_trailing_comma" {
  assert_true(
    @seqwire.validate(b"{\"\xb9\":\"0\",}", max_depth=100001) is Err(_),
  )
}

///|
test "n_object_missing_colon" {
  assert_true(@seqwire.validate(b"{\"a\" b}", max_depth=100001) is Err(_))
}

///|
test "n_object_missing_key" {
  assert_true(@seqwire.validate(b"{:\"b\"}", max_depth=100001) is Err(_))
}

///|
test "n_object_missing_semicolon" {
  assert_true(@seqwire.validate(b"{\"a\" \"b\"}", max_depth=100001) is Err(_))
}

///|
test "n_object_missing_value" {
  assert_true(@seqwire.validate(b"{\"a\":", max_depth=100001) is Err(_))
}

///|
test "n_object_no-colon" {
  assert_true(@seqwire.validate(b"{\"a\"", max_depth=100001) is Err(_))
}

///|
test "n_object_non_string_key" {
  assert_true(@seqwire.validate(b"{1:1}", max_depth=100001) is Err(_))
}

///|
test "n_object_non_string_key_but_huge_number_instead" {
  assert_true(@seqwire.validate(b"{9999E9999:1}", max_depth=100001) is Err(_))
}

///|
test "n_object_repeated_null_null" {
  assert_true(
    @seqwire.validate(b"{null:null,null:null}", max_depth=100001) is Err(_),
  )
}

///|
test "n_object_several_trailing_commas" {
  assert_true(@seqwire.validate(b"{\"id\":0,,,,,}", max_depth=100001) is Err(_))
}

///|
test "n_object_single_quote" {
  assert_true(@seqwire.validate(b"{'a':0}", max_depth=100001) is Err(_))
}

///|
test "n_object_trailing_comma" {
  assert_true(@seqwire.validate(b"{\"id\":0,}", max_depth=100001) is Err(_))
}

///|
test "n_object_trailing_comment" {
  assert_true(
    @seqwire.validate(b"{\"a\":\"b\"}/**/", max_depth=100001) is Err(_),
  )
}

///|
test "n_object_trailing_comment_open" {
  assert_true(
    @seqwire.validate(b"{\"a\":\"b\"}/**//", max_depth=100001) is Err(_),
  )
}

///|
test "n_object_trailing_comment_slash_open" {
  assert_true(@seqwire.validate(b"{\"a\":\"b\"}//", max_depth=100001) is Err(_))
}

///|
test "n_object_trailing_comment_slash_open_incomplete" {
  assert_true(@seqwire.validate(b"{\"a\":\"b\"}/", max_depth=100001) is Err(_))
}

///|
test "n_object_two_commas_in_a_row" {
  assert_true(
    @seqwire.validate(b"{\"a\":\"b\",,\"c\":\"d\"}", max_depth=100001) is Err(_),
  )
}

///|
test "n_object_unquoted_key" {
  assert_true(@seqwire.validate(b"{a: \"b\"}", max_depth=100001) is Err(_))
}

///|
test "n_object_unterminated-value" {
  assert_true(@seqwire.validate(b"{\"a\":\"a", max_depth=100001) is Err(_))
}

///|
test "n_object_with_single_string" {
  assert_true(
    @seqwire.validate(b"{ \"foo\" : \"bar\", \"a\" }", max_depth=100001)
    is Err(_),
  )
}

///|
test "n_object_with_trailing_garbage" {
  assert_true(@seqwire.validate(b"{\"a\":\"b\"}#", max_depth=100001) is Err(_))
}

///|
test "n_single_space" {
  assert_true(@seqwire.validate(b" ", max_depth=100001) is Err(_))
}

///|
test "n_string_1_surrogate_then_escape" {
  assert_true(@seqwire.validate(b"[\"\\uD800\\\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_1_surrogate_then_escape_u" {
  assert_true(
    @seqwire.validate(b"[\"\\uD800\\u\"]", max_depth=100001) is Err(_),
  )
}

///|
test "n_string_1_surrogate_then_escape_u1" {
  assert_true(
    @seqwire.validate(b"[\"\\uD800\\u1\"]", max_depth=100001) is Err(_),
  )
}

///|
test "n_string_1_surrogate_then_escape_u1x" {
  assert_true(
    @seqwire.validate(b"[\"\\uD800\\u1x\"]", max_depth=100001) is Err(_),
  )
}

///|
test "n_string_accentuated_char_no_quotes" {
  assert_true(@seqwire.validate(b"[\xc3\xa9]", max_depth=100001) is Err(_))
}

///|
test "n_string_backslash_00" {
  assert_true(@seqwire.validate(b"[\"\\\x00\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_escape_x" {
  assert_true(@seqwire.validate(b"[\"\\x00\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_escaped_backslash_bad" {
  assert_true(@seqwire.validate(b"[\"\\\\\\\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_escaped_ctrl_char_tab" {
  assert_true(@seqwire.validate(b"[\"\\\x09\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_escaped_emoji" {
  assert_true(
    @seqwire.validate(b"[\"\\\xf0\x9f\x8c\x80\"]", max_depth=100001) is Err(_),
  )
}

///|
test "n_string_incomplete_escape" {
  assert_true(@seqwire.validate(b"[\"\\\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_incomplete_escaped_character" {
  assert_true(@seqwire.validate(b"[\"\\u00A\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_incomplete_surrogate" {
  assert_true(
    @seqwire.validate(b"[\"\\uD834\\uDd\"]", max_depth=100001) is Err(_),
  )
}

///|
test "n_string_incomplete_surrogate_escape_invalid" {
  assert_true(
    @seqwire.validate(b"[\"\\uD800\\uD800\\x\"]", max_depth=100001) is Err(_),
  )
}

///|
test "n_string_invalid-utf-8-in-escape" {
  assert_true(@seqwire.validate(b"[\"\\u\xe5\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_invalid_backslash_esc" {
  assert_true(@seqwire.validate(b"[\"\\a\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_invalid_unicode_escape" {
  assert_true(@seqwire.validate(b"[\"\\uqqqq\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_invalid_utf8_after_escape" {
  assert_true(@seqwire.validate(b"[\"\\\xe5\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_leading_uescaped_thinspace" {
  assert_true(
    @seqwire.validate(b"[\\u0020\"asd\"]", max_depth=100001) is Err(_),
  )
}

///|
test "n_string_no_quotes_with_bad_escape" {
  assert_true(@seqwire.validate(b"[\\n]", max_depth=100001) is Err(_))
}

///|
test "n_string_single_doublequote" {
  assert_true(@seqwire.validate(b"\"", max_depth=100001) is Err(_))
}

///|
test "n_string_single_quote" {
  assert_true(
    @seqwire.validate(b"['single quote']", max_depth=100001) is Err(_),
  )
}

///|
test "n_string_single_string_no_double_quotes" {
  assert_true(@seqwire.validate(b"abc", max_depth=100001) is Err(_))
}

///|
test "n_string_start_escape_unclosed" {
  assert_true(@seqwire.validate(b"[\"\\", max_depth=100001) is Err(_))
}

///|
test "n_string_unescaped_ctrl_char" {
  assert_true(@seqwire.validate(b"[\"a\x00a\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_unescaped_newline" {
  assert_true(
    @seqwire.validate(b"[\"new\x0aline\"]", max_depth=100001) is Err(_),
  )
}

///|
test "n_string_unescaped_tab" {
  assert_true(@seqwire.validate(b"[\"\x09\"]", max_depth=100001) is Err(_))
}

///|
test "n_string_unicode_CapitalU" {
  assert_true(@seqwire.validate(b"\"\\UA66D\"", max_depth=100001) is Err(_))
}

///|
test "n_string_with_trailing_garbage" {
  assert_true(@seqwire.validate(b"\"\"x", max_depth=100001) is Err(_))
}

///|
test "n_structure_100000_opening_arrays" {
  assert_true(
    @seqwire.validate(Bytes::make(100000, 91), max_depth=100001) is Err(_),
  )
}

///|
test "n_structure_U+2060_word_joined" {
  assert_true(@seqwire.validate(b"[\xe2\x81\xa0]", max_depth=100001) is Err(_))
}

///|
test "n_structure_UTF8_BOM_no_data" {
  assert_true(@seqwire.validate(b"\xef\xbb\xbf", max_depth=100001) is Err(_))
}

///|
test "n_structure_angle_bracket_." {
  assert_true(@seqwire.validate(b"<.>", max_depth=100001) is Err(_))
}

///|
test "n_structure_angle_bracket_null" {
  assert_true(@seqwire.validate(b"[<null>]", max_depth=100001) is Err(_))
}

///|
test "n_structure_array_trailing_garbage" {
  assert_true(@seqwire.validate(b"[1]x", max_depth=100001) is Err(_))
}

///|
test "n_structure_array_with_extra_array_close" {
  assert_true(@seqwire.validate(b"[1]]", max_depth=100001) is Err(_))
}

///|
test "n_structure_array_with_unclosed_string" {
  assert_true(@seqwire.validate(b"[\"asd]", max_depth=100001) is Err(_))
}

///|
test "n_structure_ascii-unicode-identifier" {
  assert_true(@seqwire.validate(b"a\xc3\xa5", max_depth=100001) is Err(_))
}

///|
test "n_structure_capitalized_True" {
  assert_true(@seqwire.validate(b"[True]", max_depth=100001) is Err(_))
}

///|
test "n_structure_close_unopened_array" {
  assert_true(@seqwire.validate(b"1]", max_depth=100001) is Err(_))
}

///|
test "n_structure_comma_instead_of_closing_brace" {
  assert_true(@seqwire.validate(b"{\"x\": true,", max_depth=100001) is Err(_))
}

///|
test "n_structure_double_array" {
  assert_true(@seqwire.validate(b"[][]", max_depth=100001) is Err(_))
}

///|
test "n_structure_end_array" {
  assert_true(@seqwire.validate(b"]", max_depth=100001) is Err(_))
}

///|
test "n_structure_incomplete_UTF8_BOM" {
  assert_true(@seqwire.validate(b"\xef\xbb{}", max_depth=100001) is Err(_))
}

///|
test "n_structure_lone-invalid-utf-8" {
  assert_true(@seqwire.validate(b"\xe5", max_depth=100001) is Err(_))
}

///|
test "n_structure_lone-open-bracket" {
  assert_true(@seqwire.validate(b"[", max_depth=100001) is Err(_))
}

///|
test "n_structure_no_data" {
  assert_true(@seqwire.validate(b"", max_depth=100001) is Err(_))
}

///|
test "n_structure_null-byte-outside-string" {
  assert_true(@seqwire.validate(b"[\x00]", max_depth=100001) is Err(_))
}

///|
test "n_structure_number_with_trailing_garbage" {
  assert_true(@seqwire.validate(b"2@", max_depth=100001) is Err(_))
}

///|
test "n_structure_object_followed_by_closing_object" {
  assert_true(@seqwire.validate(b"{}}", max_depth=100001) is Err(_))
}

///|
test "n_structure_object_unclosed_no_value" {
  assert_true(@seqwire.validate(b"{\"\":", max_depth=100001) is Err(_))
}

///|
test "n_structure_object_with_comment" {
  assert_true(
    @seqwire.validate(b"{\"a\":/*comment*/\"b\"}", max_depth=100001) is Err(_),
  )
}

///|
test "n_structure_object_with_trailing_garbage" {
  assert_true(
    @seqwire.validate(b"{\"a\": true} \"x\"", max_depth=100001) is Err(_),
  )
}

///|
test "n_structure_open_array_apostrophe" {
  assert_true(@seqwire.validate(b"['", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_array_comma" {
  assert_true(@seqwire.validate(b"[,", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_array_object" {
  assert_true(
    @seqwire.validate(
      Bytes::makei(250001, i => if i == 250000 { 10 } else { b"[{\"\":"[i % 5] }),
      max_depth=100001,
    )
    is Err(_),
  )
}

///|
test "n_structure_open_array_open_object" {
  assert_true(@seqwire.validate(b"[{", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_array_open_string" {
  assert_true(@seqwire.validate(b"[\"a", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_array_string" {
  assert_true(@seqwire.validate(b"[\"a\"", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_object" {
  assert_true(@seqwire.validate(b"{", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_object_close_array" {
  assert_true(@seqwire.validate(b"{]", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_object_comma" {
  assert_true(@seqwire.validate(b"{,", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_object_open_array" {
  assert_true(@seqwire.validate(b"{[", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_object_open_string" {
  assert_true(@seqwire.validate(b"{\"a", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_object_string_with_apostrophes" {
  assert_true(@seqwire.validate(b"{'a'", max_depth=100001) is Err(_))
}

///|
test "n_structure_open_open" {
  assert_true(
    @seqwire.validate(b"[\"\\{[\"\\{[\"\\{[\"\\{", max_depth=100001) is Err(_),
  )
}

///|
test "n_structure_single_eacute" {
  assert_true(@seqwire.validate(b"\xe9", max_depth=100001) is Err(_))
}

///|
test "n_structure_single_star" {
  assert_true(@seqwire.validate(b"*", max_depth=100001) is Err(_))
}

///|
test "n_structure_trailing_#" {
  assert_true(
    @seqwire.validate(b"{\"a\":\"b\"}#{}", max_depth=100001) is Err(_),
  )
}

///|
test "n_structure_uescaped_LF_before_string" {
  assert_true(@seqwire.validate(b"[\\u000A\"\"]", max_depth=100001) is Err(_))
}

///|
test "n_structure_unclosed_array" {
  assert_true(@seqwire.validate(b"[1", max_depth=100001) is Err(_))
}

///|
test "n_structure_unclosed_array_partial_null" {
  assert_true(@seqwire.validate(b"[ false, nul", max_depth=100001) is Err(_))
}

///|
test "n_structure_unclosed_array_unfinished_false" {
  assert_true(@seqwire.validate(b"[ true, fals", max_depth=100001) is Err(_))
}

///|
test "n_structure_unclosed_array_unfinished_true" {
  assert_true(@seqwire.validate(b"[ false, tru", max_depth=100001) is Err(_))
}

///|
test "n_structure_unclosed_object" {
  assert_true(
    @seqwire.validate(b"{\"asd\":\"asd\"", max_depth=100001) is Err(_),
  )
}

///|
test "n_structure_unicode-identifier" {
  assert_true(@seqwire.validate(b"\xc3\xa5", max_depth=100001) is Err(_))
}

///|
test "n_structure_whitespace_U+2060_word_joiner" {
  assert_true(@seqwire.validate(b"[\xe2\x81\xa0]", max_depth=100001) is Err(_))
}

///|
test "n_structure_whitespace_formfeed" {
  assert_true(@seqwire.validate(b"[\x0c]", max_depth=100001) is Err(_))
}
