///|
/// 1,024 JSON text sequence records with an unroundable identifier.
/// Fixture generation is outside the measured closures.
fn telemetry() -> Bytes {
  let out = @buffer.Buffer()
  for _ in 0..<1024 {
    out.write_bytesview(
      b"\x1e{\"id\":9007199254740993,\"ok\":true,\"v\":[1,-0.40,2e+8]}\n",
    )
  }
  out.to_bytes()
}

///|
test "borrowed visitor" (b : @bench.T) {
  let data = telemetry()
  b.bench(() => {
    let mut total = 0
    @seqwire.visit(data, row => {
      if row.result is Ok(doc) {
        total += doc.raw.length()
      }
    })
    b.keep(total)
  })
}

///|
test "collect frames" (b : @bench.T) {
  let data = telemetry()
  b.bench(() => b.keep(@seqwire.decode(data)))
}

///|
test "stream in 127 byte chunks" (b : @bench.T) {
  let data = telemetry()
  b.bench(() => {
    let reader = @seqwire.Decoder::new()
    let mut i = 0
    let mut total = 0
    while i < data.length() {
      let stop = if i + 127 < data.length() { i + 127 } else { data.length() }
      for row in reader.feed(data[i:stop]) {
        if row.result is Ok(doc) {
          total += doc.raw.length()
        }
      }
      i = stop
    }
    for row in reader.finish() {
      if row.result is Ok(doc) {
        total += doc.raw.length()
      }
    }
    b.keep(total)
  })
}
