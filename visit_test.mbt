///|
test "visitor preserves original backing storage and slice boundaries" {
  let bytes = b"xx\x1e  [1,2] \x1e{}\nyy"
  let mut count = 0
  @seqwire.visit(bytes[2:bytes.length() - 2], frame => {
    let doc = frame.result.unwrap()
    assert_true(physical_equal(doc.raw.data(), bytes))
    count += 1
  })
  assert_eq(count, 2)
}

///|
test "visitor exposes failures and continues" {
  let issues = []
  @seqwire.visit(
    b"0\nbad\n1234\n",
    frame => if frame.result is Err(d) { issues.push(d.offset) },
    format=Ndjson,
    max_bytes=3,
  )
  assert_eq(issues, [2L, 9L])
}

///|
test "previously overflowed prefix cannot become valid at next delimiter" {
  let reader = @seqwire.Decoder::new(max_bytes=2)
  ignore(reader.feed(b"\x1e123"))
  bad(reader.feed(b"{}\x1e")[0], 3, TooLong)
}

///|
test "segmented record detaches when buffer is reused" {
  let reader = @seqwire.Decoder::new(format=Ndjson)
  ignore(reader.feed(b"\"a"))
  let first = reader.feed(b"b\"\n\"z")[0]
  good(reader.feed(b"z\"\n")[0], "\"zz\"")
  good(first, "\"ab\"")
}
