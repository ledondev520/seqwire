# JSONTestSuite fixtures

The three corpus files embed the bytes of all 318 files under
[nst/JSONTestSuite, test_parsing](https://github.com/nst/JSONTestSuite/tree/1ef36fa01286573e846ac449e8683f8833c5b26a/test_parsing)
in MoonBit test cases. Names are the original filenames without the extension.
The three long repetitive cases are constructed in memory. No filesystem,
network or external serializer is used by the tests. See LICENSE.JSONTestSuite.

* y — accept the 95 valid texts.
* n — reject the 188 invalid texts. These run with a depth budget of
  100001 so the two large malformed cases exercise syntax, not just a limit.
* i — policy checks only. Accept ten arbitrary-magnitude numbers. Reject
  non-UTF-8, surrogate errors, BOM and 500 levels under the default depth
  budget. A separate test accepts the nested example with an increased limit.

Run from the module root with `moon test tests`. This is an independent
JSON grammar corpus, not an official test suite for RFC 7464 framing.
