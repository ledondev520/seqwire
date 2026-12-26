///|
/// Machine-readable diagnostics. Offsets point at the first offending byte,
/// or one past the end when another byte was required.
#derive(Eq, Debug)
pub(all) enum Reason {
  ExpectedValue
  ExpectedDigit
  LeadingZero
  BadLiteral
  ControlByte
  BadEscape
  BadHex
  UnpairedSurrogate
  BadUtf8
  UnclosedString
  ExpectedKey
  ExpectedColon
  ExpectedCommaOrEnd
  TrailingData
  TooDeep
  MissingSeparator
  TruncatedScalar
  TooLong
  InteriorCR
  MissingLF
}

///|
priv suberror Fault {
  Fault(Int32, Reason)
}

///|
fn ws(b : Byte) -> Bool {
  b == 32 || b == 9 || b == 10 || b == 13
}

///|
fn digit(b : Byte) -> Bool {
  b >= 48 && b <= 57
}

///|
fn digits(s : BytesView, at : Int32) -> Int32 raise Fault {
  let mut i = at
  while i < s.length() && digit(s[i]) {
    i += 1
  }
  if i == at {
    raise Fault(at, ExpectedDigit)
  }
  i
}

///|
/// Scan without converting through a floating-point number.
fn number_end(s : BytesView, at : Int32) -> Int32 raise Fault {
  let mut i = if s[at] == 45 { at + 1 } else { at }
  if i < s.length() && s[i] == 48 {
    i += 1
    if i < s.length() && digit(s[i]) {
      raise Fault(i, LeadingZero)
    }
  } else {
    i = digits(s, i)
  }
  if i < s.length() && s[i] == 46 {
    i = digits(s, i + 1)
  }
  if i < s.length() && (s[i] == 69 || s[i] == 101) {
    i += 1
    if i < s.length() && (s[i] == 43 || s[i] == 45) {
      i += 1
    }
    i = digits(s, i)
  }
  i
}

///|
fn hex_quad(s : BytesView, at : Int32) -> Int32 raise Fault {
  let mut code = 0
  for j in 0..<4 {
    let i = at + j
    if i >= s.length() {
      raise Fault(i, BadHex)
    }
    let c = s[i].to_int()
    let nibble = match c {
      48..<=57 => c - 48
      65..<=70 => c - 55
      97..<=102 => c - 87
      _ => raise Fault(i, BadHex)
    }
    code = code * 16 + nibble
  }
  code
}

///|
/// The first continuation byte constrains overlong encodings, surrogate
/// code points and scalars above U+10FFFF. All others are 0x80..0xBF.
fn scalar_end(s : BytesView, i : Int32) -> Int32 raise Fault {
  let (width, lo, hi) = match s[i].to_int() {
    0xc2..<=0xdf => (2, 0x80, 0xbf)
    0xe0 => (3, 0xa0, 0xbf)
    0xed => (3, 0x80, 0x9f)
    0xe1..<=0xef => (3, 0x80, 0xbf)
    0xf0 => (4, 0x90, 0xbf)
    0xf4 => (4, 0x80, 0x8f)
    0xf1..<=0xf3 => (4, 0x80, 0xbf)
    _ => raise Fault(i, BadUtf8)
  }
  for j in 1..<width {
    if i + j >= s.length() {
      raise Fault(i + j, BadUtf8)
    }
    let c = s[i + j].to_int()
    if c < 0x80 || c > 0xbf || (j == 1 && (c < lo || c > hi)) {
      raise Fault(i + j, BadUtf8)
    }
  }
  i + width
}

///|
fn escape_end(s : BytesView, at : Int32) -> Int32 raise Fault {
  if at >= s.length() {
    raise Fault(at, BadEscape)
  }
  match s[at].to_int() {
    34 | 47 | 92 | 98 | 102 | 110 | 114 | 116 => at + 1
    117 => {
      let code = hex_quad(s, at + 1)
      let p = at + 5
      if code >= 0xdc00 && code <= 0xdfff {
        raise Fault(at - 1, UnpairedSurrogate)
      }
      if code < 0xd800 || code > 0xdbff {
        return p
      }
      if p + 1 >= s.length() || s[p] != 92 || s[p + 1] != 117 {
        raise Fault(p, UnpairedSurrogate)
      }
      let low = hex_quad(s, p + 2)
      if low < 0xdc00 || low > 0xdfff {
        raise Fault(p, UnpairedSurrogate)
      }
      p + 6
    }
    _ => raise Fault(at, BadEscape)
  }
}

///|
fn string_end(s : BytesView, at : Int32) -> Int32 raise Fault {
  let mut i = at + 1
  while i < s.length() {
    match s[i].to_int() {
      34 => return i + 1
      92 => i = escape_end(s, i + 1)
      0..<=31 => raise Fault(i, ControlByte)
      128..<=255 => i = scalar_end(s, i)
      _ => i += 1
    }
  }
  raise Fault(i, UnclosedString)
}

///|
fn atom_end(s : BytesView, at : Int32) -> Int32 raise Fault {
  if at >= s.length() {
    raise Fault(at, ExpectedValue)
  }
  let word : Bytes = match s[at].to_int() {
    34 => return string_end(s, at)
    45 | 48..<=57 => return number_end(s, at)
    116 => b"true"
    102 => b"false"
    110 => b"null"
    _ => raise Fault(at, ExpectedValue)
  }
  for j in 1..<word.length() {
    if at + j >= s.length() || s[at + j] != word[j] {
      raise Fault(at + j, BadLiteral)
    }
  }
  at + word.length()
}
