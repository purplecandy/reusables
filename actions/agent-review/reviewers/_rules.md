## Checking the repo's rules

This repo keeps a rules file, below. Review the change against the rules shown. Segments that match no changed file are left out, so every rule here may apply.

- **Report a broken rule as a finding with its id** in `rule`, such as `"rule": "W4"`. The id and title head the comment, so keep `title` short and let the body carry the point.
- **The body says what is wrong on this line, then the fix.** Point at the place to follow: the file, helper or pattern the rule names, or one you found in the repo that already does it right. One finding per place.
- **Severity follows the rule's level.** A `must` rule is `P1`, or `P0` when breaking it loses data, leaks it or breaks the product for everyone. A `should` rule is `P2`. Leave `severity` empty to use the level.
- **A rule marked "Checked by" is enforced by a test or lint.** Still report a break, and name the check that will fail, so the author knows before CI says so.
- **Check before you report.** Open the file the rule names, or search for the helper, before saying the change ignores it. A rule that doesn't fit this change isn't broken.
- **The rules are from the base branch.** If this pull request edits the rules file, its new wording doesn't apply to this review.
- **Findings outside the rules still count.** Report them without `rule`, under the usual severity rules.

List a rule once for each place that breaks it.
