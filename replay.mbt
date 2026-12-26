///|
/// Minimal restart state. Seek to offset in the *same immutable stream*
/// before resuming. A partial candidate is replayed from its first byte
/// (including its RS), never reconstructed from a parsed prefix.
#derive(Eq, Debug)
pub struct Checkpoint {
  offset : Int64
  format : Format
  max_bytes : Int32
  max_depth : Int32
}

///|
/// Take a replay point after processing all frames returned by feed. In
/// sequence mode this may rewind one byte even at a clean RS boundary.
pub fn Decoder::checkpoint(self : Decoder) -> Checkpoint {
  let offset = if self.format == Sequence && self.armed {
    self.start - 1
  } else {
    self.start
  }
  { offset, format: self.format, max_bytes: self.limit, max_depth: self.depth, }
}

///|
/// Resume with the same limits and absolute diagnostics. The caller owns
/// the input source and must supply bytes starting exactly at offset.
pub fn Checkpoint::restart(self : Checkpoint) -> Decoder {
  let reader = Decoder::new(
    format=self.format,
    max_bytes=self.max_bytes,
    max_depth=self.max_depth,
  )
  reader.start = self.offset
  reader.pos = self.offset
  reader
}
