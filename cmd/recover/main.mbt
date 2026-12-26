///|
/// The first write ends in the middle of a large integer. The second
/// contains a torn top-level number followed by another valid record.
fn main {
  let reader = @seqwire.Decoder::new()
  let rows = reader.feed(b"\x1e{\n  \"id\": 90071992")
  rows.append(reader.feed(b"54740993\n}\n\x1e12\x1e{\"ok\":true}\n"))
  rows.append(reader.finish())
  for row in rows {
    match row.to_line() {
      Err(error) => println("reject \{error.describe()}")
      Ok(line) => {
        let value = @utf8.decode_lossy(line.bytes[:line.bytes.length() - 1])
        println("accept \{value}")
        if row.start == 1 && line.original(6) is Some(at) {
          println("id starts at input byte \{at}")
        }
      }
    }
  }
}
