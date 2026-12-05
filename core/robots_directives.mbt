///|
/// Recognize page-wide Robots meta directives as complete tokens.
pub fn blocks_link_discovery(content : String) -> Bool {
  content
  .to_lower()
  .replace_all(old=",", new=" ")
  .replace_all(old="\t", new=" ")
  .replace_all(old="\r", new=" ")
  .replace_all(old="\n", new=" ")
  .replace_all(old="\u000c", new=" ")
  .split(" ")
  .any(s => s == "nofollow" || s == "none")
}
