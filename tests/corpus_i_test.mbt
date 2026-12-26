// Test data (c) 2016 Nicolas Seriot, MIT. See LICENSE.JSONTestSuite.

///|
test "i_number_double_huge_neg_exp" {
  assert_true(@seqwire.validate(b"[123.456e-789]") is Ok(_))
}

///|
test "i_number_huge_exp" {
  assert_true(
    @seqwire.validate(
      b"[0.4e00669999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999969999999006]",
    )
    is Ok(_),
  )
}

///|
test "i_number_neg_int_huge_exp" {
  assert_true(@seqwire.validate(b"[-1e+9999]") is Ok(_))
}

///|
test "i_number_pos_double_huge_exp" {
  assert_true(@seqwire.validate(b"[1.5e+9999]") is Ok(_))
}

///|
test "i_number_real_neg_overflow" {
  assert_true(@seqwire.validate(b"[-123123e100000]") is Ok(_))
}

///|
test "i_number_real_pos_overflow" {
  assert_true(@seqwire.validate(b"[123123e100000]") is Ok(_))
}

///|
test "i_number_real_underflow" {
  assert_true(@seqwire.validate(b"[123e-10000000]") is Ok(_))
}

///|
test "i_number_too_big_neg_int" {
  assert_true(@seqwire.validate(b"[-123123123123123123123123123123]") is Ok(_))
}

///|
test "i_number_too_big_pos_int" {
  assert_true(@seqwire.validate(b"[100000000000000000000]") is Ok(_))
}

///|
test "i_number_very_big_negative_int" {
  assert_true(
    @seqwire.validate(b"[-237462374673276894279832749832423479823246327846]")
    is Ok(_),
  )
}

///|
test "i_object_key_lone_2nd_surrogate" {
  assert_true(@seqwire.validate(b"{\"\\uDFAA\":0}") is Err(_))
}

///|
test "i_string_1st_surrogate_but_2nd_missing" {
  assert_true(@seqwire.validate(b"[\"\\uDADA\"]") is Err(_))
}

///|
test "i_string_1st_valid_surrogate_2nd_invalid" {
  assert_true(@seqwire.validate(b"[\"\\uD888\\u1234\"]") is Err(_))
}

///|
test "i_string_UTF-16LE_with_BOM" {
  assert_true(
    @seqwire.validate(b"\xff\xfe[\x00\"\x00\xe9\x00\"\x00]\x00") is Err(_),
  )
}

///|
test "i_string_UTF-8_invalid_sequence" {
  assert_true(@seqwire.validate(b"[\"\xe6\x97\xa5\xd1\x88\xfa\"]") is Err(_))
}

///|
test "i_string_UTF8_surrogate_U+D800" {
  assert_true(@seqwire.validate(b"[\"\xed\xa0\x80\"]") is Err(_))
}

///|
test "i_string_incomplete_surrogate_and_escape_valid" {
  assert_true(@seqwire.validate(b"[\"\\uD800\\n\"]") is Err(_))
}

///|
test "i_string_incomplete_surrogate_pair" {
  assert_true(@seqwire.validate(b"[\"\\uDd1ea\"]") is Err(_))
}

///|
test "i_string_incomplete_surrogates_escape_valid" {
  assert_true(@seqwire.validate(b"[\"\\uD800\\uD800\\n\"]") is Err(_))
}

///|
test "i_string_invalid_lonely_surrogate" {
  assert_true(@seqwire.validate(b"[\"\\ud800\"]") is Err(_))
}

///|
test "i_string_invalid_surrogate" {
  assert_true(@seqwire.validate(b"[\"\\ud800abc\"]") is Err(_))
}

///|
test "i_string_invalid_utf-8" {
  assert_true(@seqwire.validate(b"[\"\xff\"]") is Err(_))
}

///|
test "i_string_inverted_surrogates_U+1D11E" {
  assert_true(@seqwire.validate(b"[\"\\uDd1e\\uD834\"]") is Err(_))
}

///|
test "i_string_iso_latin_1" {
  assert_true(@seqwire.validate(b"[\"\xe9\"]") is Err(_))
}

///|
test "i_string_lone_second_surrogate" {
  assert_true(@seqwire.validate(b"[\"\\uDFAA\"]") is Err(_))
}

///|
test "i_string_lone_utf8_continuation_byte" {
  assert_true(@seqwire.validate(b"[\"\x81\"]") is Err(_))
}

///|
test "i_string_not_in_unicode_range" {
  assert_true(@seqwire.validate(b"[\"\xf4\xbf\xbf\xbf\"]") is Err(_))
}

///|
test "i_string_overlong_sequence_2_bytes" {
  assert_true(@seqwire.validate(b"[\"\xc0\xaf\"]") is Err(_))
}

///|
test "i_string_overlong_sequence_6_bytes" {
  assert_true(@seqwire.validate(b"[\"\xfc\x83\xbf\xbf\xbf\xbf\"]") is Err(_))
}

///|
test "i_string_overlong_sequence_6_bytes_null" {
  assert_true(@seqwire.validate(b"[\"\xfc\x80\x80\x80\x80\x80\"]") is Err(_))
}

///|
test "i_string_truncated-utf-8" {
  assert_true(@seqwire.validate(b"[\"\xe0\xff\"]") is Err(_))
}

///|
test "i_string_utf16BE_no_BOM" {
  assert_true(@seqwire.validate(b"\x00[\x00\"\x00\xe9\x00\"\x00]") is Err(_))
}

///|
test "i_string_utf16LE_no_BOM" {
  assert_true(@seqwire.validate(b"[\x00\"\x00\xe9\x00\"\x00]\x00") is Err(_))
}

///|
test "i_structure_500_nested_arrays" {
  assert_true(
    @seqwire.validate(Bytes::makei(1000, i => if i < 500 { 91 } else { 93 }))
    is Err(_),
  )
}

///|
test "i_structure_UTF-8_BOM_empty_object" {
  assert_true(@seqwire.validate(b"\xef\xbb\xbf{}") is Err(_))
}
