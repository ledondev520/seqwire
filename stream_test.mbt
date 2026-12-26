///|
fn bad(
  frame : @seqwire.Frame,
  offset : Int64,
  reason : @seqwire.Reason,
) -> Unit raise {
  guard frame.result is Err(d) else { fail("expected rejected candidate") }
  assert_eq(d.offset, offset)
  assert_eq(d.reason, reason)
}

///|
fn good(frame : @seqwire.Frame, text : String) -> Unit raise {
  assert_eq(frame.result.unwrap().text(), text)
}

///|
test "RFC 7464 empty input" {
  assert_true(@seqwire.decode(b"").is_empty())
}

///|
test "runs of separators are not empty records" {
  let frames = @seqwire.decode(b"\x1e\x1e[]\x1e\x1e")
  assert_eq(frames.length(), 1)
  assert_eq(frames[0].start, 2L)
  assert_eq(frames[0].stop, 4L)
  good(frames[0], "[]")
}

///|
test "reject preamble once before first separator" {
  let frames = @seqwire.decode(b"noise\x1e{}\n")
  bad(frames[0], 0, MissingSeparator)
  good(frames[1], "{}")
}

///|
test "unframed text never silently accepted" {
  bad(@seqwire.decode(b"true\n")[0], 0, MissingSeparator)
}

///|
test "top level number without canary before separator" {
  let frames = @seqwire.decode(b"\x1e123\x1e4\n")
  bad(frames[0], 4, TruncatedScalar)
  good(frames[1], "4")
}

///|
test "true without canary at EOF" {
  bad(@seqwire.decode(b"\x1etrue")[0], 5, TruncatedScalar)
}

///|
test "null without canary at EOF" {
  bad(@seqwire.decode(b"\x1e null")[0], 6, TruncatedScalar)
}

///|
test "false without canary at EOF" {
  bad(@seqwire.decode(b"\x1efalse")[0], 6, TruncatedScalar)
}

///|
test "any JSON whitespace counts as canary" {
  let frames = @seqwire.decode(b"\x1e0 \x1efalse\r\x1enull\t\x1etrue\n")
  for i, value in ["0", "false", "null", "true"] {
    good(frames[i], value)
  }
}

///|
test "self-delimiting string may end at EOF" {
  good(@seqwire.decode(b"\x1e\"foo\"")[0], "\"foo\"")
}

///|
test "escaped separator remains data" {
  good(@seqwire.decode(b"\x1e\"\\u001e\"\n")[0], "\"\\u001e\"")
}

///|
test "raw separator cuts broken string and re-arms" {
  let frames = @seqwire.decode(b"\x1e\"foo\x1e[]\n")
  bad(frames[0], 5, UnclosedString)
  good(frames[1], "[]")
}

///|
test "multiline sequence record keeps line breaks" {
  good(@seqwire.decode(b"\x1e[\n 1,\r\n 2\n]\n")[0], "[\n 1,\r\n 2\n]")
}

///|
test "do not release JSON before trailing garbage is known" {
  let r = @seqwire.Decoder::new()
  assert_true(r.feed(b"\x1e\"foo\"\n").is_empty())
  bad(r.feed(b"456\n\x1e")[0], 7, TrailingData)
}

///|
test "truefalse is one invalid frame" {
  bad(@seqwire.decode(b"\x1etruefalse\x1e")[0], 5, TrailingData)
}

///|
test "whitespace-only candidate is reported" {
  bad(@seqwire.decode(b"\x1e \t\x1e")[0], 3, ExpectedValue)
}

///|
test "depth rejection resynchronizes" {
  let frames = @seqwire.decode(b"\x1e[[2]]\x1e[3]", max_depth=1)
  bad(frames[0], 2, TooDeep)
  good(frames[1], "[3]")
}

///|
test "discard oversized record across boundaries" {
  let r = @seqwire.Decoder::new(max_bytes=3)
  ignore(r.feed(b"\x1e123"))
  assert_eq(r.buffered(), 3)
  ignore(r.feed(Bytes::make(8192, 32)))
  assert_eq(r.buffered(), 0)
  let frames = r.feed(b"!\x1e{}\n\x1e")
  bad(frames[0], 4, TooLong)
  assert_eq(frames[0].stop, 8197L)
  good(frames[1], "{}")
  assert_eq(r.position(), 8202L)
}

///|
test "zero byte cap" {
  bad(@seqwire.decode(b"\x1e0\n", max_bytes=0)[0], 1, TooLong)
}

///|
test "EOF is idempotent and previous record stays immutable" {
  let r = @seqwire.Decoder::new()
  ignore(r.feed(b"\x1e[]"))
  let frame = r.finish()[0]
  assert_true(r.finish().is_empty())
  ignore(r.feed(b"\x1e{}"))
  good(r.finish()[0], "{}")
  good(frame, "[]")
  assert_eq(r.position(), 6L)
}
