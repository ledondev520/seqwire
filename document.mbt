///|
/// A byte position in the input stream, counting from zero.
#derive(Eq, Debug)
pub struct Diagnostic {
  offset : Int64
  reason : Reason
}

///|
/// A complete value. raw is a view of the original representation, excluding
/// surrounding JSON whitespace. Internal whitespace and escapes are intact.
/// leading counts the skipped bytes from input start (or frame.start).
#derive(Eq, Debug)
pub struct Document {
  raw : BytesView
  leading : Int32
}

///|
/// Return UTF-8 text without interpreting JSON strings or numeric tokens.
pub fn Document::text(self : Document) -> String {
  @utf8.decode_lossy(self.raw)
}

///|
fn skip(s : BytesView, at : Int32) -> Int32 {
  let mut i = at
  while i < s.length() && ws(s[i]) {
    i += 1
  }
  i
}

///|
fn member_start(s : BytesView, at : Int32) -> Int32 raise Fault {
  if at >= s.length() || s[at] != 34 {
    raise Fault(at, ExpectedKey)
  }
  let colon = skip(s, string_end(s, at))
  if colon == s.length() || s[colon] != 58 {
    raise Fault(colon, ExpectedColon)
  }
  skip(s, colon + 1)
}

///|
/// Stack entries are the required closing bytes. Entering a non-empty
/// object consumes its key and colon before the next value iteration.
fn value_end(s : BytesView, at : Int32, depth : Int32) -> Int32 raise Fault {
  let stack : Array[Byte] = []
  let mut i = at
  while i < s.length() {
    if s[i] == 91 || s[i] == 123 {
      if stack.length() >= depth {
        raise Fault(i, TooDeep)
      }
      let closing : Byte = if s[i] == 91 { 93 } else { 125 }
      i = skip(s, i + 1)
      if i < s.length() && s[i] == closing {
        i += 1
      } else {
        stack.push(closing)
        if closing == 125 {
          i = member_start(s, i)
        }
        continue
      }
    } else {
      i = atom_end(s, i)
    }
    // One completed value can close several ancestors.
    while stack.length() > 0 {
      let closing = stack[stack.length() - 1]
      i = skip(s, i)
      if i == s.length() {
        raise Fault(i, ExpectedCommaOrEnd)
      }
      if s[i] == 44 {
        i = skip(s, i + 1)
        if closing == 125 {
          i = member_start(s, i)
        }
        break
      }
      if s[i] != closing {
        raise Fault(i, ExpectedCommaOrEnd)
      }
      ignore(stack.pop())
      i += 1
    }
    if stack.is_empty() {
      return i
    }
  }
  raise Fault(i, ExpectedValue)
}

///|
/// Validate exactly one UTF-8 JSON text. Numbers are never rounded. A depth
/// limit of zero (or less) allows only scalar values. The view retains its
/// backing buffer, so copy a small slice first if it must outlive a large file.
pub fn validate(
  input : BytesView,
  max_depth~ : Int32 = 256,
) -> Result[Document, Diagnostic] {
  let start = skip(input, 0)
  try {
    let stop = value_end(input, start, max_depth)
    let tail = skip(input, stop)
    if tail != input.length() {
      raise Fault(tail, TrailingData)
    }
    Ok({ raw: input[start:stop], leading: start, })
  } catch {
    Fault(pos, reason) => Err({ offset: pos.to_int64(), reason, })
  }
}
