///|
test "output index maps past framing, indentation and CRLF" {
  let line = @seqwire.decode(b"\x1e \t[\r\n  1, 2 ]\n")[0].to_line().unwrap()
  assert_eq(line.bytes, b"[1,2]\n")
  for i, offset in [3L, 8L, 9L, 11L, 13L] {
    assert_eq(line.original(i), Some(offset))
  }
}

///|
test "synthetic LF has no origin" {
  let line = @seqwire.decode(b"123\n", format=Ndjson)[0].to_line().unwrap()
  assert_eq(line.original(-1), None)
  assert_eq(line.original(2), Some(2L))
  assert_eq(line.original(3), None)
  assert_eq(line.original(4), None)
}

///|
test "bad frame retains original absolute error" {
  assert_true(
    @seqwire.decode(b"\x1e[]\x1e-")[1].to_line()
    is Err({ offset: 5, reason: ExpectedDigit, }),
  )
}

///|
test "mapping ignores underlying slice start" {
  let input = b"xx1\n 2\n"
  let line = @seqwire.decode(input[2:], format=Ndjson)[1].to_line().unwrap()
  assert_eq(line.original(0), Some(3L))
}

///|
test "every emitted byte points to the matching source byte across chunk splits" {
  let input = b"\x1e{}\n\x1e \n{ \"label\" : \"\xe6\x9c\x88 \\\" x\", \t \"d\" : 1.00e-8 }\n"
  for cut in 0..<=input.length() {
    let r = @seqwire.Decoder::new()
    let frames = r.feed(input[:cut])
    frames.append(r.feed(input[cut:]))
    frames.append(r.finish())
    let line = frames[1].to_line().unwrap()
    assert_eq(line.bytes, frames[1].result.unwrap().encode(format=Ndjson))
    let mut last = -1
    for i in 0..<(line.bytes.length() - 1) {
      let at = line.original(i).unwrap().to_int()
      assert_true(at > last)
      assert_eq(line.bytes[i], input[at])
      last = at
    }
  }
}
