///|
fn accepts(input : BytesView) -> Unit raise {
  let doc = @seqwire.validate(input).unwrap()
  assert_true(doc.raw == input)
}

///|
fn rejects(
  input : BytesView,
  pos : Int64,
  reason : @seqwire.Reason,
) -> Unit raise {
  guard @seqwire.validate(input) is Err(d) else {
    fail("expected invalid JSON")
  }
  assert_eq(d.reason, reason)
  assert_eq(d.offset, pos)
}

///|
test "keep duplicate names, interior layout, and decimal spelling" {
  let doc = @seqwire.validate(b" \t{\"x\": -0, \"x\":7.90e+009}\r\n").unwrap()
  assert_eq(doc.text(), "{\"x\": -0, \"x\":7.90e+009}")
}

///|
test "nested empty and nonempty containers" {
  accepts(b"[{}, [1, 2, true, false], {\"a\": [null, \"b\"]}]")
}

///|
test "scalar depth zero" {
  assert_true(@seqwire.validate(b"42", max_depth=0) is Ok(_))
  assert_true(
    @seqwire.validate(b"{}", max_depth=0)
    is Err({ offset: 0, reason: TooDeep, }),
  )
}

///|
test "depth boundary counts all open containers including empties" {
  assert_true(
    @seqwire.validate(b"[[{}]]", max_depth=2)
    is Err({ offset: 2, reason: TooDeep, }),
  )
  assert_true(@seqwire.validate(b"[[{}]]", max_depth=3) is Ok(_))
}

///|
test "trailing text after whitespace" {
  rejects(b"[] \r\n42", 5, TrailingData)
}

///|
test "array trailing comma" {
  rejects(b"[1,]", 3, ExpectedValue)
}

///|
test "object trailing comma" {
  rejects(b"{\"n\":1,}", 7, ExpectedKey)
}

///|
test "unquoted name" {
  rejects(b" {foo:1}", 2, ExpectedKey)
}

///|
test "missing colon" {
  rejects(b"{\"n\" 1}", 5, ExpectedColon)
}

///|
test "mismatched closer" {
  rejects(b"{\"n\":[true}", 10, ExpectedCommaOrEnd)
}

///|
test "missing element after comma" {
  rejects(b"[0, ", 4, ExpectedValue)
}

///|
test "unclosed array" {
  rejects(b"[false", 6, ExpectedCommaOrEnd)
}

///|
test "empty input" {
  rejects(b"", 0, ExpectedValue)
}

///|
test "whitespace only" {
  rejects(b"\r\n\t ", 4, ExpectedValue)
}

///|
test "unescaped control" {
  rejects(b"\"one\nline\"", 4, ControlByte)
}

///|
test "unfinished string" {
  rejects(b"\"tail", 5, UnclosedString)
}

///|
test "unknown escape" {
  rejects(b"\"\\q\"", 2, BadEscape)
}

///|
test "short Unicode escape" {
  rejects(b"\"\\u12", 5, BadHex)
}

///|
test "unpaired low surrogate" {
  rejects(b"\"\\uDFFF\"", 1, UnpairedSurrogate)
}

///|
test "high surrogate followed by ordinary code point" {
  rejects(b"\"\\uD800\\u0061\"", 7, UnpairedSurrogate)
}

///|
test "truncated reserved word" {
  rejects(b"tru", 3, BadLiteral)
}

///|
test "leading zero after sign" {
  rejects(b"-01", 2, LeadingZero)
}

///|
test "fraction requires a digit" {
  rejects(b"23.", 3, ExpectedDigit)
}

///|
test "exponent requires a digit" {
  rejects(b"1.5e+", 5, ExpectedDigit)
}

///|
test "no host numeric limits" {
  accepts(b"[9007199254740993,-1e9999,0.12345678901234567890]")
}
