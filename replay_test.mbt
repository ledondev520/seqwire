///|
fn replay_all_splits(
  data : BytesView,
  format : @seqwire.Format,
  cap : Int32,
) -> Unit raise {
  let expected = @seqwire.decode(data, format~, max_bytes=cap, max_depth=2)
  for cut in 0..<=data.length() {
    let reader = @seqwire.Decoder::new(format~, max_bytes=cap, max_depth=2)
    let got = reader.feed(data[:cut])
    let point = reader.checkpoint()
    assert_true(point.offset >= 0 && point.offset <= cut.to_int64())
    let next = point.restart()
    got.append(next.feed(data[point.offset.to_int():]))
    got.append(next.finish())
    assert_eq(got, expected)
    assert_eq(next.position(), data.length().to_int64())
  }
}

///|
test "restart with preamble, repeated separators, nested values and truncated tail" {
  replay_all_splits(b"abc\x1e\x1e{}\n\x1e[[[0]]]\x1e10", Sequence, 30)
}

///|
test "restart while discarding oversized candidate" {
  replay_all_splits(b"\x1e123456789\n\x1e3\n\x1e{}", Sequence, 3)
}

///|
test "restart at every byte of NDJSON including a split CRLF" {
  replay_all_splits(b"\ntrue\r\n[1,2]\n3", Ndjson, 5)
}

///|
test "restart JSON Lines preserves unterminated tail" {
  replay_all_splits(b"1\n2\n\"last\"", JsonLines, 6)
}

///|
test "checkpoint after EOF is at end of stream" {
  let reader = @seqwire.Decoder::new()
  ignore(reader.feed(b"\x1e[true]"))
  ignore(reader.finish())
  assert_eq(reader.checkpoint().offset, 7L)
}

///|
test "resumed decoder keeps original absolute error offset" {
  let reader = @seqwire.Decoder::new()
  ignore(reader.feed(b"\x1e0\n\x1e["))
  let point = reader.checkpoint()
  assert_eq(point.offset, 3L)
  bad(point.restart().feed(b"\x1e[?\x1e")[0], 5, ExpectedValue)
}
