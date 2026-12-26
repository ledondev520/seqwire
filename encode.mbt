///|
/// Append a whitespace-free JSON text. Escapes are copied exactly, including
/// escaped slashes, embedded spaces and the original case of hex digits.
fn compact_runs(raw : BytesView, keep : (Int32, BytesView) -> Unit) -> Unit {
  let mut quoted = false
  let mut i = 0
  let mut start = 0
  while i < raw.length() {
    let c = raw[i]
    if quoted && c == 92 {
      // A validated string always has an escape byte following backslash.
      i += 2
      continue
    }
    if c == 34 {
      quoted = !quoted
    }
    if !quoted && ws(c) {
      keep(start, raw[start:i])
      i = skip(raw, i)
      start = i
    } else {
      i += 1
    }
  }
  keep(start, raw[start:])
}

///|
/// Append a complete framed value to a caller-owned buffer. Line formats
/// always compact. Sequence preserves internal layout unless compact=true.
pub fn Document::write_to(
  self : Document,
  out : @buffer.Buffer,
  format~ : Format = Sequence,
  compact~ : Bool = false,
) -> Unit {
  if format == Sequence {
    out.write_byte(30)
  }
  if compact || format != Sequence {
    compact_runs(self.raw, (_, part) => out.write_bytesview(part))
  } else {
    out.write_bytesview(self.raw)
  }
  out.write_byte(10)
}

///|
/// Return one RS + JSON + LF record, or one compact JSON line.
pub fn Document::encode(
  self : Document,
  format~ : Format = Sequence,
  compact~ : Bool = false,
) -> Bytes {
  let out = @buffer.Buffer()
  self.write_to(out, format~, compact~)
  out.to_bytes()
}

///|
/// Validate before encoding so malformed input never produces a partial line.
pub fn encode(
  input : BytesView,
  format~ : Format = Sequence,
  compact~ : Bool = false,
  max_depth~ : Int32 = 256,
) -> Result[Bytes, Diagnostic] {
  match validate(input, max_depth~) {
    Ok(doc) => Ok(doc.encode(format~, compact~))
    Err(d) => Err(d)
  }
}
