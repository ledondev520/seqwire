///|
/// Stable, payload-free explanation for logs. Branch on Reason in programs.
pub fn Reason::message(self : Reason) -> String {
  match self {
    ExpectedValue => "expected a JSON value"
    ExpectedDigit => "expected a decimal digit"
    LeadingZero => "leading zero in a number"
    BadLiteral => "expected true, false or null"
    ControlByte => "unescaped control byte in a string"
    BadEscape => "invalid string escape"
    BadHex => "expected four hexadecimal digits"
    UnpairedSurrogate => "expected a Unicode scalar or paired surrogates"
    BadUtf8 => "invalid UTF-8 sequence"
    UnclosedString => "missing closing quote"
    ExpectedKey => "expected a quoted object key"
    ExpectedColon => "expected a colon after an object key"
    ExpectedCommaOrEnd => "expected a comma or matching closing delimiter"
    TrailingData => "unexpected data after the JSON value"
    TooDeep => "container depth limit exceeded"
    MissingSeparator => "expected a record separator"
    TruncatedScalar => "possible truncation: missing whitespace after scalar"
    TooLong => "record byte limit exceeded"
    InteriorCR => "unexpected carriage return inside NDJSON"
    MissingLF => "NDJSON requires a final line feed"
  }
}

///|
/// Format an error without reflecting any untrusted payload into a log.
pub fn Diagnostic::describe(self : Diagnostic) -> String {
  "byte \{self.offset}: \{self.reason.message()}"
}
