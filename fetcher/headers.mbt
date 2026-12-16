///|
fn token(name : String) -> Bool {
  !name.is_empty() &&
  name
  .iter()
  .all(c => {
    (c >= 'a' && c <= 'z') ||
    (c >= '0' && c <= '9') ||
    "!#$%&'*+-.^_`|~".contains(c.to_string())
  })
}

///|
fn header_value(value : String) -> Bool {
  value.iter().all(c => (c.to_int() >= 32 && c.to_int() != 127) || c == '\t')
}

///|
// Content-Type is already lowercased. A quoted parameter may contain
// semicolons, equals signs and quoted-pairs such as an escaped quote.
fn supported_charset(content_type : String) -> Bool {
  let mut media = true
  let mut seen = false
  let mut quoted = false
  let mut escaped = false
  let mut closed = false
  let mut name : String? = None
  let field = StringBuilder()
  for c in content_type + ";" {
    if quoted {
      if escaped {
        field.write_char(c)
        escaped = false
      } else if c == '\\' {
        escaped = true
      } else if c == '"' {
        quoted = false
        closed = true
      } else {
        field.write_char(c)
      }
    } else if c == ';' {
      if !media {
        let value = field.to_string()
        let param = if closed { value } else { value.trim().to_owned() }
        if name is Some(key) {
          if !closed && !token(param) {
            return false
          }
          if key == "charset" {
            if seen || (param != "utf-8" && param != "us-ascii") {
              return false
            }
            seen = true
          }
        } else if !param.is_empty() {
          return false
        }
      }
      media = false
      field.reset()
      name = None
      closed = false
    } else if media {
      continue
    } else if closed {
      if c != ' ' && c != '\t' {
        return false
      }
    } else if c == '=' && name is None {
      let key = field.to_string().trim().to_owned()
      if !token(key) {
        return false
      }
      name = Some(key)
      field.reset()
    } else if c == '"' {
      if name is None || !field.to_string().trim().is_empty() {
        return false
      }
      field.reset()
      quoted = true
    } else {
      field.write_char(c)
    }
  }
  !quoted
}
