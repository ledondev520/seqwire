///|
/// Half-open candidate span [start, stop), excluding RS. Errors use absolute
/// byte offsets even if the input was delivered in many chunks.
#derive(Eq, Debug)
pub struct Frame {
  start : Int64
  stop : Int64
  result : Result[Document, Diagnostic]
}

///|
/// One single-writer decoder per stream. Oversized candidates are drained
/// without retaining their bytes until the next record boundary.
struct Decoder {
  limit : Int32
  depth : Int32
  pending : @buffer.Buffer
  mut start : Int64
  mut pos : Int64
  mut armed : Bool
  mut overflow : Bool
}

///|
/// Construct an RFC 7464 reader. Limits count bytes after the separator,
/// including whitespace. Nonpositive byte limits reject every nonempty frame.
pub fn Decoder::new(
  max_bytes~ : Int32 = 1048576,
  max_depth~ : Int32 = 256,
) -> Decoder {
  {
    limit: if max_bytes < 0 {
      0
    } else {
      max_bytes
    },
    depth: max_depth,
    pending: @buffer.Buffer(),
    start: 0,
    pos: 0,
    armed: false,
    overflow: false,
  }
}

///|
/// Total bytes consumed, including discarded data and incomplete frames.
pub fn Decoder::position(self : Decoder) -> Int64 {
  self.pos
}

///|
/// Number of candidate bytes stored, excluding previously returned frames.
pub fn Decoder::buffered(self : Decoder) -> Int32 {
  self.pending.length()
}

///|
fn Decoder::append(self : Decoder, data : BytesView) -> Unit {
  self.pos += data.length().to_int64()
  if !self.armed || self.overflow {
    return
  }
  if data.length() > self.limit - self.pending.length() {
    self.overflow = true
    self.pending.reset()
  } else {
    self.pending.write_bytesview(data)
  }
}

///|
fn Decoder::evaluate(self : Decoder) -> Result[Document, Diagnostic] {
  if !self.armed {
    return Err({ offset: self.start, reason: MissingSeparator, })
  }
  if self.overflow {
    return Err({ offset: self.start + self.limit.to_int64(), reason: TooLong, })
  }
  let data = self.pending.to_bytes()
  match validate(data, max_depth=self.depth) {
    Err(d) => Err({ offset: self.start + d.offset, reason: d.reason, })
    Ok(doc) => {
      // RFC 7464 §2.4 requires a whitespace canary after a number or
      // literal. A valid prefix at the end could be a truncated value.
      let c = doc.raw[0]
      if c != 34 && c != 91 && c != 123 && !ws(data[data.length() - 1]) {
        return Err({ offset: self.pos, reason: TruncatedScalar, })
      }
      Ok(doc)
    }
  }
}

///|
fn Decoder::boundary(self : Decoder, out : Array[Frame], eof : Bool) -> Unit {
  if self.start != self.pos {
    out.push({ start: self.start, stop: self.pos, result: self.evaluate(), })
  }
  self.pending.reset()
  self.overflow = false
  self.armed = !eof
  if !eof {
    self.pos += 1
  }
  self.start = self.pos
}

///|
/// Consume an arbitrary byte fragment. A candidate is committed only after
/// its delimiter, so invalid suffixes cannot leak a partial success.
pub fn Decoder::feed(self : Decoder, chunk : BytesView) -> Array[Frame] {
  let out = []
  let mut start = 0
  for i in 0..<chunk.length() {
    if chunk[i] == 30 {
      self.append(chunk[start:i])
      self.boundary(out, false)
      start = i + 1
    }
  }
  self.append(chunk[start:])
  out
}

///|
/// Flush EOF. A repeated call returns an empty array. A subsequent feed
/// begins a fresh stream at the current absolute position.
pub fn Decoder::finish(self : Decoder) -> Array[Frame] {
  let out = []
  self.boundary(out, true)
  out
}

///|
/// Decode a complete sequence, including its last record.
pub fn decode(
  data : BytesView,
  max_bytes~ : Int32 = 1048576,
  max_depth~ : Int32 = 256,
) -> Array[Frame] {
  let reader = Decoder::new(max_bytes~, max_depth~)
  let out = reader.feed(data)
  out.append(reader.finish())
  out
}
