///|
/// Sequence uses ASCII RS before each candidate. Ndjson requires a line
/// terminator and forbids interior CR. JsonLines permits the last LF to be
/// absent. Both line formats report blank lines as invalid JSON.
#derive(Eq, Debug)
pub(all) enum Format {
  Sequence
  Ndjson
  JsonLines
}

///|
/// Half-open candidate span [start, stop), excluding RS or LF. Errors use absolute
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
  format : Format
  delimiter : Byte
  limit : Int32
  depth : Int32
  pending : @buffer.Buffer
  mut start : Int64
  mut pos : Int64
  mut armed : Bool
  mut overflow : Bool
}

///|
/// Construct a reader. Limits count candidate bytes except the delimiter,
/// including whitespace. Nonpositive byte limits reject every nonempty frame.
pub fn Decoder::new(
  format~ : Format = Sequence,
  max_bytes~ : Int32 = 1048576,
  max_depth~ : Int32 = 256,
) -> Decoder {
  {
    format,
    delimiter: if format == Sequence {
      30
    } else {
      10
    },
    limit: if max_bytes < 0 {
      0
    } else {
      max_bytes
    },
    depth: max_depth,
    pending: @buffer.Buffer(),
    start: 0,
    pos: 0,
    armed: format != Sequence,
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
fn Decoder::evaluate(
  self : Decoder,
  data : BytesView,
  eof : Bool,
) -> Result[Document, Diagnostic] {
  if !self.armed {
    return Err({ offset: self.start, reason: MissingSeparator, })
  }
  if self.overflow {
    return Err({ offset: self.start + self.limit.to_int64(), reason: TooLong, })
  }
  if self.format == Ndjson {
    for i in 0..<data.length() {
      if data[i] == 13 && (eof || i != data.length() - 1) {
        return Err({ offset: self.start + i.to_int64(), reason: InteriorCR, })
      }
    }
    if eof {
      return Err({ offset: self.pos, reason: MissingLF, })
    }
  }
  match validate(data, max_depth=self.depth) {
    Err(d) => Err({ offset: self.start + d.offset, reason: d.reason, })
    Ok(doc) => {
      // RFC 7464 §2.4 requires a whitespace canary after a number or
      // literal. A valid prefix at the end could be a truncated value.
      let c = doc.raw[0]
      if self.format == Sequence &&
        c != 34 &&
        c != 91 &&
        c != 123 &&
        !ws(data[data.length() - 1]) {
        return Err({ offset: self.pos, reason: TruncatedScalar, })
      }
      Ok(doc)
    }
  }
}

///|
/// Commit a whole candidate. A record that spans chunks must be detached
/// from the reusable pending buffer; a contiguous record can be borrowed.
fn Decoder::commit_frame(
  self : Decoder,
  tail : BytesView,
  eof : Bool,
  emit : (Frame) -> Unit raise?,
) -> Unit raise? {
  let data = if self.pending.is_empty() {
    self.pos += tail.length().to_int64()
    self.overflow = self.overflow || tail.length() > self.limit
    tail
  } else {
    self.append(tail)
    self.pending.to_bytes()[:]
  }
  if self.start != self.pos || (!eof && self.format != Sequence) {
    emit({
      start: self.start,
      stop: self.pos,
      result: self.evaluate(data, eof),
    })
  }
  self.pending.reset()
  self.overflow = false
  self.armed = !eof || self.format != Sequence
  if !eof {
    self.pos += 1
  }
  self.start = self.pos
}

///|
fn Decoder::consume(
  self : Decoder,
  chunk : BytesView,
  eof : Bool,
  emit : (Frame) -> Unit raise?,
) -> Unit raise? {
  let mut start = 0
  for i in 0..<chunk.length() {
    if chunk[i] == self.delimiter {
      self.commit_frame(chunk[start:i], false, emit)
      start = i + 1
    }
  }
  if eof {
    self.commit_frame(chunk[start:], true, emit)
  } else {
    self.append(chunk[start:])
  }
}

///|
/// Consume an arbitrary fragment. Returned documents can retain this chunk.
/// A candidate is committed only after its delimiter, so an invalid suffix
/// cannot leak a partial success.
pub fn Decoder::feed(self : Decoder, chunk : BytesView) -> Array[Frame] {
  let out = []
  self.consume(chunk, false, frame => out.push(frame))
  out
}

///|
/// Flush EOF. A repeated call returns an empty array. A subsequent feed
/// begins a fresh stream at the current absolute position.
pub fn Decoder::finish(self : Decoder) -> Array[Frame] {
  let out = []
  self.consume(b"", true, frame => out.push(frame))
  out
}

///|
/// Visit a complete input without copying payload bytes or collecting an
/// array. The callback may raise to stop. A retained view pins the input.
pub fn visit(
  data : BytesView,
  emit : (Frame) -> Unit raise?,
  format~ : Format = Sequence,
  max_bytes~ : Int32 = 1048576,
  max_depth~ : Int32 = 256,
) -> Unit raise? {
  let reader = Decoder::new(format~, max_bytes~, max_depth~)
  reader.consume(data, true, emit)
}

///|
/// Collect all frames from one input. Documents borrow their source bytes.
pub fn decode(
  data : BytesView,
  format~ : Format = Sequence,
  max_bytes~ : Int32 = 1048576,
  max_depth~ : Int32 = 256,
) -> Array[Frame] {
  let out = []
  visit(data, frame => out.push(frame), format~, max_bytes~, max_depth~)
  out
}
