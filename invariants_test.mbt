///|
/// Compare the borrowing and streaming paths at every split, including
/// empty feeds and splits inside invalid UTF-8 or escape sequences.
fn all_cuts(
  data : BytesView,
  format : @seqwire.Format,
  cap : Int32,
) -> Unit raise {
  let expected = @seqwire.decode(data, format~, max_bytes=cap)
  for cut in 0..<=data.length() {
    let r = @seqwire.Decoder::new(format~, max_bytes=cap)
    let got = r.feed(data[:cut])
    assert_true(r.feed(b"").is_empty())
    got.append(r.feed(data[cut:]))
    got.append(r.finish())
    assert_eq(got, expected)
    assert_eq(r.buffered(), 0)
    assert_eq(r.position(), data.length().to_int64())
  }
}

///|
test "every cut through UTF-8 and surrogate escapes" {
  all_cuts(b"\x1e\"\xf0\x9f\x9a\x80\"\x1e\"\\uD83D\\uDE80\"\n", Sequence, 256)
}

///|
test "every cut through noise, malformed data, and adjacent RS bytes" {
  all_cuts(b"\xffx\x1e\x1e\"\xc0\xff\"\x1e[]\x1e\r\x1e", Sequence, 5)
}

///|
test "all cut positions and all small limits" {
  let data = b"01\n\n \r\n\"abc\"\n[0]\n"
  for n in 0..<=8 {
    all_cuts(data, Ndjson, n)
    all_cuts(data, JsonLines, n)
    all_cuts(b"\x1e0\n\x1e[]\x1e\"abc\"\x1e\x1e4", Sequence, n)
  }
}

///|
test "every fragmentation of a short damaged stream" {
  let input = b"\x1e1\n\x1e?\x1e{}"
  let want = @seqwire.decode(input)
  for mask in 0..<(1 << (input.length() - 1)) {
    let r = @seqwire.Decoder::new()
    let frames = []
    let mut from = 0
    for i in 1..<input.length() {
      if (mask & (1 << (i - 1))) != 0 {
        frames.append(r.feed(input[from:i]))
        from = i
      }
    }
    frames.append(r.feed(input[from:]))
    frames.append(r.finish())
    assert_eq(frames, want)
  }
}

///|
test "all byte substitutions before a valid restart marker" {
  for n in 0..<256 {
    let bytes = Bytes::makei(6, i => {
      if i == 1 {
        n.to_byte()
      } else {
        b"\x1e?\x1e[]\n"[i]
      }
    })
    let frames = @seqwire.decode(bytes)
    good(frames[frames.length() - 1], "[]")
    assert_eq(frames[frames.length() - 1].start, 3L)
  }
}

///|
test "all raw ASCII controls rejected inside JSON strings" {
  for n in 0..<32 {
    let input = Bytes::makei(3, i => if i == 1 { n.to_byte() } else { 34 })
    rejects(input, 1, ControlByte)
  }
}

///|
test "RFC 3629 scalar boundary encodings" {
  accepts(
    b"\"\xc2\x80\xdf\xbf\xe0\xa0\x80\xed\x9f\xbf\xee\x80\x80\xf0\x90\x80\x80\xf4\x8f\xbf\xbf\"",
  )
}

///|
test "UTF-8 overlong scalar starts at invalid continuation" {
  rejects(b"\"\xe0\x9f\xbf\"", 2, BadUtf8)
}

///|
test "UTF-8 raw surrogate" {
  rejects(b"\"\xed\xa0\x80\"", 2, BadUtf8)
}

///|
test "UTF-8 greater than Unicode maximum" {
  rejects(b"\"\xf4\x90\x80\x80\"", 2, BadUtf8)
}

///|
test "UTF-8 truncated four-byte character" {
  rejects(b"\"\xf0\x90", 3, BadUtf8)
}

///|
test "diagnostic counts bytes rather than UTF-16 code units" {
  rejects(b"[\"\xf0\x9f\x9a\x80\",?]", 8, ExpectedValue)
}

///|
test "500 arrays are a configurable resource decision" {
  let input = Bytes::makei(1000, i => if i < 500 { 91 } else { 93 })
  assert_true(@seqwire.validate(input, max_depth=500) is Ok(_))
}

///|
test "50000 nested valid arrays do not consume the call stack" {
  let input = Bytes::makei(100000, i => if i < 50000 { 91 } else { 93 })
  assert_true(@seqwire.validate(input, max_depth=50000) is Ok(_))
}

///|
test "negative limits saturate at scalar-only or no candidate bytes" {
  assert_true(
    @seqwire.validate(b"[]", max_depth=-1)
    is Err({ offset: 0, reason: TooDeep, }),
  )
  bad(@seqwire.decode(b"\x1e[]", max_bytes=-1)[0], 1, TooLong)
}

///|
test "compaction reaches a fixed point on generated records" {
  for i in 0..<128 {
    let b = @buffer.Buffer()
    b.write_string_utf8("[ \n { \"x\" : \{i}.00e-1, \"x\" : \"  \{i}\" } \t ]")
    let first = @seqwire.encode(b.to_bytes(), format=Ndjson).unwrap()
    let second = @seqwire.encode(first, format=Ndjson).unwrap()
    assert_eq(first, second)
    assert_true(@seqwire.decode(second, format=Ndjson)[0].result is Ok(_))
  }
}

///|
test "bounded memory across a sustained oversized stream" {
  let r = @seqwire.Decoder::new(format=Ndjson, max_bytes=31)
  let block = Bytes::make(1024, 97)
  for _ in 0..<1024 {
    assert_true(r.feed(block).is_empty())
    assert_true(r.buffered() <= 31)
  }
  let frames = r.feed(b"\n42\n")
  bad(frames[0], 31, TooLong)
  good(frames[1], "42")
  assert_eq(frames[1].start, 1048577L)
}
