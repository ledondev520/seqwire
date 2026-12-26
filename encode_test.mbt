///|
test "RFC 7464 number round trip" {
  let bytes = @seqwire.encode(b" 9007199254740993 ").unwrap()
  assert_eq(bytes, b"\x1e9007199254740993\n")
  good(@seqwire.decode(bytes)[0], "9007199254740993")
}

///|
test "encoder refuses multiple input texts" {
  assert_true(
    @seqwire.encode(b"{}\n42") is Err({ offset: 3, reason: TrailingData, }),
  )
}

///|
test "encoder honors depth" {
  assert_true(
    @seqwire.encode(b"[[]]", max_depth=1)
    is Err({ offset: 1, reason: TooDeep, }),
  )
}

///|
test "sequence preserves interior layout" {
  assert_eq(@seqwire.encode(b"[\n 1,  2 ]").unwrap(), b"\x1e[\n 1,  2 ]\n")
}

///|
test "sequence compact mode" {
  assert_eq(
    @seqwire.encode(b"[ 1,\t2 ]", compact=true).unwrap(),
    b"\x1e[1,2]\n",
  )
}

///|
test "line writer preserves whitespace in strings and duplicate keys" {
  let bytes = @seqwire.encode(
    b"{\n \"a b\" : \"  c \", \"a b\" : -0.00E+4 }",
    format=Ndjson,
  ).unwrap()
  assert_eq(bytes, b"{\"a b\":\"  c \",\"a b\":-0.00E+4}\n")
}

///|
test "escaped quotes do not close strings" {
  let bytes = @seqwire.encode(
    b"[ \"a\\\" b\", \"c\\\\\", \"\\u00aF\" ]",
    format=JsonLines,
  ).unwrap()
  assert_eq(bytes, b"[\"a\\\" b\",\"c\\\\\",\"\\u00aF\"]\n")
}

///|
test "transcode only validated records using caller buffer" {
  let out = @buffer.Buffer()
  for frame in @seqwire.decode(b"\x1e[\n1]\x1e?\x1e-0\n") {
    if frame.result is Ok(doc) {
      doc.write_to(out, format=Ndjson)
    }
  }
  assert_eq(out.to_bytes(), b"[1]\n-0\n")
}
