///|
priv struct Run {
  output : Int32
  source : Int64
}

///|
/// A compact NDJSON line including LF, plus a sparse reverse map from
/// output bytes to the input stream. Does not retain the source buffer.
pub struct MappedLine {
  bytes : Bytes
  priv runs : Array[Run]
}

///|
/// Map a zero-based byte index into this line to its original stream offset.
/// The added LF and out-of-bounds positions have no source. O(log runs).
pub fn MappedLine::original(self : MappedLine, index : Int32) -> Int64? {
  if index < 0 || index >= self.bytes.length() - 1 {
    return None
  }
  let mut lo = 0
  let mut hi = self.runs.length()
  // Nonempty validated texts always contribute a first run at output 0.
  while lo + 1 < hi {
    let mid = lo + (hi - lo) / 2
    if self.runs[mid].output <= index {
      lo = mid
    } else {
      hi = mid
    }
  }
  let run = self.runs[lo]
  Some(run.source + (index - run.output).to_int64())
}

///|
/// Compact a valid frame and keep origin information for downstream
/// validation errors. An invalid frame returns its original diagnostic.
pub fn Frame::to_line(self : Frame) -> Result[MappedLine, Diagnostic] {
  match self.result {
    Err(d) => Err(d)
    Ok(doc) => {
      let base = self.start + doc.leading.to_int64()
      let out = @buffer.Buffer()
      let runs : Array[Run] = []
      compact_runs(doc.raw, (at, part) => {
        runs.push({ output: out.length(), source: base + at.to_int64(), })
        out.write_bytesview(part)
      })
      out.write_byte(10)
      Ok({ bytes: out.to_bytes(), runs, })
    }
  }
}
