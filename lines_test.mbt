///|
test "CRLF split across buffers" {
  let r = @seqwire.Decoder::new(format=Ndjson)
  assert_true(r.feed(b"1\r").is_empty())
  let frames = r.feed(b"\n2\n")
  good(frames[0], "1")
  assert_eq(frames[0].stop, 2L)
  assert_eq(frames[1].start, 3L)
  good(frames[1], "2")
  assert_true(r.finish().is_empty())
}

///|
test "NDJSON requires final LF" {
  bad(@seqwire.decode(b"{}", format=Ndjson)[0], 2, MissingLF)
}

///|
test "JSON Lines accepts last number without LF" {
  good(@seqwire.decode(b"42", format=JsonLines)[0], "42")
}

///|
test "blank lines are visible to caller" {
  let frames = @seqwire.decode(b"\n\r\n \t\n", format=Ndjson)
  assert_eq(frames.length(), 3)
  bad(frames[0], 0, ExpectedValue)
  bad(frames[1], 2, ExpectedValue)
  bad(frames[2], 5, ExpectedValue)
}

///|
test "line breaks inside pretty JSON create independent candidates" {
  let frames = @seqwire.decode(b"[\n]\n42\n", format=Ndjson)
  bad(frames[0], 1, ExpectedValue)
  bad(frames[1], 2, ExpectedValue)
  good(frames[2], "42")
}

///|
test "NDJSON forbids raw interior CR" {
  bad(@seqwire.decode(b"[1,\r2]\n", format=Ndjson)[0], 3, InteriorCR)
}

///|
test "JSON Lines permits interior CR as whitespace" {
  good(@seqwire.decode(b"[1,\r2]\n", format=JsonLines)[0], "[1,\r2]")
}

///|
test "NDJSON double CR" {
  bad(@seqwire.decode(b"1\r\r\n", format=Ndjson)[0], 1, InteriorCR)
}

///|
test "RS does not resynchronize line formats" {
  let frames = @seqwire.decode(b"\x1e{}\nnull\n", format=Ndjson)
  bad(frames[0], 0, ExpectedValue)
  good(frames[1], "null")
}

///|
test "LF is outside the byte limit" {
  let frames = @seqwire.decode(b"123\n1234\n5\n", format=Ndjson, max_bytes=3)
  good(frames[0], "123")
  bad(frames[1], 7, TooLong)
  good(frames[2], "5")
}

///|
test "empty line stream yields no synthetic row" {
  assert_true(@seqwire.decode(b"", format=JsonLines).is_empty())
}

///|
test "feed after line EOF stays line-oriented" {
  let r = @seqwire.Decoder::new(format=JsonLines)
  ignore(r.feed(b"123"))
  good(r.finish()[0], "123")
  good(r.feed(b"456\n")[0], "456")
}
