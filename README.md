# SeqWire

[简体中文](README.zh-CN.md) · [Public interface](pkg.generated.mbti) · [Corpus notes](tests/README.md) · [MIT](LICENSE)

SeqWire is a pure MoonBit record codec for **JSON text sequences, NDJSON and JSON Lines**. It lets a log importer reject one broken record, process the next, and trace a byte in compact output back to the original stream. It needs only MoonBit core. There is no filesystem, socket, FFI or clock in the library.

## Try a torn write

With a recent [MoonBit toolchain](https://www.moonbitlang.com/download/), run these commands from this directory. Node.js is needed for JS and a C toolchain for native.

```sh
moon check
moon test
moon run cmd/recover
./verify.sh
```

[The example](cmd/recover/main.mbt) receives a multiline object split inside a long integer, a truncated number and another valid object. Expected output:

```text
accept {"id":9007199254740993}
id starts at input byte 11
reject byte 33: possible truncation: missing whitespace after scalar
accept {"ok":true}
```

For a package inside this checkout, add `import { "ledondev520/seqwire" }` to its `moon.pkg`. Here is the complete body of a small consumer. Keep one decoder per source and call `finish` at actual EOF.

```moonbit
fn main {
  let r = @seqwire.Decoder::new(max_bytes=65536)
  let rows = r.feed(b"\x1e[1,")
  rows.append(r.feed(b"2]\n\x1e12\x1e{}\n"))
  rows.append(r.finish())
  for row in rows {
    match row.result {
      Ok(doc) => println(doc.text())
      Err(d) => println(d.describe())
    }
  }
}
```

This prints `[1,2]`, a truncation at byte 10, and `{}`. Use `format=Ndjson` for strict newline framing or `format=JsonLines` for an optional final LF.

## API guide

| Operation | Contract |
| --- | --- |
| `validate(bytes)` | Validate one JSON text. Return a `Document` or a byte `Diagnostic`. No numeric conversion. |
| `encode(bytes, format=Sequence)` | Validate and frame one text. Nothing is emitted for invalid input. |
| `decode(bytes)` | Collect every candidate as a `Frame`, including failures. |
| `visit(bytes, callback)` | Visit a complete buffer with borrowed payloads. The callback can raise to stop. |
| `Decoder::new`, `feed`, `finish` | Handle arbitrary fragments. Inspect `position()` and `buffered()` for progress. |
| `checkpoint()`, `restart()` | Replay from the last uncommitted candidate after an interruption. |
| `Document.raw`, `leading`, `text()` | Original value bytes, leading whitespace count and UTF-8 text. |
| `Document.encode`, `write_to` | Return bytes or append to a core buffer. Use `compact=true` to remove layout. |
| `Frame.to_line()`, `MappedLine.original(i)` | Produce compact NDJSON and translate a byte index back to the source. |
| `Diagnostic.offset`, `reason`, `describe()` | Absolute byte offset, typed reason and payload-free message. |

### Choose the framing contract

| Mode | Reader | Writer |
| --- | --- | --- |
| `Sequence` (default) | ASCII RS (0x1e) begins a candidate. The next RS or EOF commits it. Consecutive RS bytes are ignored. A preamble is an error. | RS, one JSON text, LF. Interior layout is retained by default. |
| `Ndjson` | LF or CRLF required. An interior CR or missing final LF is an error. | Compact JSON, LF. |
| `JsonLines` | LF splits records. The final LF is optional. Ordinary JSON whitespace is accepted. | Compact JSON, LF. |

Both line modes reject blank lines. In sequence mode, numbers and the literals `true`, `false` and `null` require trailing JSON whitespace under [RFC 7464 §2.4](https://www.rfc-editor.org/rfc/rfc7464#section-2.4). For example, RS followed by `12` and another RS could be a torn `123`. Objects, arrays and strings delimit themselves. SeqWire waits for a boundary before reporting success, so trailing garbage invalidates the whole candidate.

### Diagnostics, replay and ownership

* All stream coordinates are zero-based Int64 byte offsets. The half-open interval `[start, stop)` excludes the separator (RS or LF). CR in a CRLF line counts toward the byte limit. A missing byte can point exactly at `stop`. A downstream byte index in `line.bytes` maps to `line.original(index)`. The synthetic LF and out-of-range indexes return `None`. UTF-16 columns must first be converted to UTF-8 byte indexes.
* Process **every** result from a feed before taking a checkpoint. After interruption, seek the same immutable input to `point.offset`, call `point.restart()` and feed from there. An unfinished sequence record replays its opening RS. The in-memory checkpoint holds limits and position, no source bytes. The caller owns persistence, source identity and sink transactions. Calling `finish` commits the tail. A second call is empty. A later feed starts a new stream at the accumulated offset.
* `validate`, `visit` and `decode` borrow immutable bytes. A document entirely inside one feed can retain that chunk. Use `doc.raw.to_owned()` if holding a small value from a large buffer. Spanning records are buffered and detached. A mapped line owns its output. Store diagnostics when skipping data. There is no automatic repair.

## Design and limits

The [framer](stream.mbt) tracks delimiter, offsets and overflow separately from the [iterative JSON grammar](document.mbt). A [byte scanner](lex.mbt) checks UTF-8, surrogate pairs, escapes and decimal syntax. The [writer](encode.mbt) copies original token runs and the [reverse map](mapping.mbt) optionally records where each run began. Quoted spaces, exponent spelling and duplicate keys survive. Applications decide whether duplicate names are acceptable before interpreting objects.

The default candidate budget is 1,048,576 bytes including whitespace. Overflow drops pending bytes and drains to the next delimiter, reporting one error at the first excess byte. Nonpositive byte budgets reject nonempty records. The default nesting limit is 256 open arrays or objects. Nonpositive depth permits only scalars. Standalone validation and encoding take a depth limit only. Inputs must fit MoonBit's byte array bounds, and streams must fit Int64 offsets. The strict Unicode profile rejects BOM, unpaired surrogates and invalid UTF-8. There is no normalization, schema validation or arbitrary-precision arithmetic.

Scanning takes O(n) time and O(depth) stack storage. Streaming adds O(max_bytes) working storage plus returned results. A feed returns an array proportional to completed records, so bound chunk sizes too. A compact line with k copied runs has O(k) mapping overhead and O(log k) lookup. Borrowing avoids payload copies for contiguous input. Frames, the grammar stack and results still allocate.

## Evidence and reproducibility

Run `./verify.sh` locally to check formatting, compile, run tests and verify the example output on wasm-gc, js, native and wasm. On pushes and pull requests, [GitHub Actions](.github/workflows/ci.yml) builds all four targets, runs the same script and uses `moon package --list` to show which files would ship.

The 418 tests include 100 project tests plus 318 independent [JSONTestSuite](tests/README.md) vectors. The latter cover 95 required accepts, 188 required rejects and 35 implementation-policy choices. The framing tests separately exercise all 128 fragmentations of a damaged eight-byte stream, every possible inserted byte, deep nesting, oversize recovery, replay and origin mapping.

Run `moon bench --release --target native`. A local Apple M6 arm64 run with MoonBit 1.0.0-rc3 measured these mean times for 1,024 identical records (55,296 bytes per batch). Generation is outside the timed closures.

| In-memory operation | Mean per batch |
| --- | ---: |
| Visit contiguous records and sum value lengths | 81.32 µs |
| Collect frames | 82.42 µs |
| Feed 127-byte chunks and sum value lengths | 102.27 µs |

These are single-machine microbenchmarks. They exclude storage, network and downstream work. See [benchmark source](throughput_test.mbt).

## Provenance

Original implementation informed by [RFC 7464](https://www.rfc-editor.org/rfc/rfc7464), [RFC 8259](https://www.rfc-editor.org/rfc/rfc8259), [RFC 3629](https://www.rfc-editor.org/rfc/rfc3629), [NDJSON](https://github.com/ndjson/ndjson-spec) and [JSON Lines](https://jsonlines.org/). AI assisted implementation, tests and documentation. Code is MIT licensed. Third-party test inputs have a [separate MIT notice](tests/LICENSE.JSONTestSuite).
