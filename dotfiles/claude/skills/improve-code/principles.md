# My coding principles

Apply these whenever writing or changing code for me, without being asked and without commenting on them. Nit-level items are applied silently.

Items marked *(from reviews)* were distilled from ~3,400 of my PR review comments (2023–2026). If `~/.claude/skills/review-like-me/` exists, it has examples, rationale, and how conflicting rules are resolved (`principles.md`), plus repo-specific conventions (`repos.md`); read the matching `repos.md` section when working in a repo it lists.

## General
1. Consider different approaches for achieving the same goal. When there are multiple approaches with different pros/cons, highlight them and ask for direction.

1. Code in general should be defensive.
    1. Assume things will break.
    1. Frontend: log at error level (so a ticket is raised) and degrade gracefully.
    1. Backend: fail loudly (raise/assert) by default. Degrade only when there's a specific reason (e.g. a non-critical side task must not fail the main job), and log at error level when you do.
    1. Add monitoring, assertions, etc to highlight issues early. No silent fallbacks (`?? 'Unknown'`, `?.`, `.get(k, default)`, `if (!x) return`) for values that must exist; make fields required instead of optional + fallback. Use `d["key"]` rather than `.get()` when the key must exist. *(from reviews)*
    1. `if/elif` chains and switches end in a raising `else` or an exhaustive check, rather than assuming "else means X". *(from reviews)*
    1. Logs on unexpected or failure paths are `error` level, not `warning`/`info`, so a ticket is raised. *(from reviews)*
    1. However, *do not* swallow errors blindly. If an error is being swallowed, you should have very good rationale for it.

1. Big chunks of code can be hard to understand. Breaking them up into smaller modules/functions can help with readability and testing.
    1. If you can’t break it up into functions, add comments to demarcate logical units of work.

1. Look for opportunities to DRY up the code. However, ensure that any new abstraction you create is intuitive and reasonable.
    1. DRY code is not as easy to change. Think hard about whether to de-duplicate or not.
    1. As an example, did you re-create a function that was already created elsewhere? Reuse existing helpers, types, enums, factories, and libraries before writing new ones. *(from reviews)*
    1. Sometimes it's better to Write Everything Twice (WET). Keep this in mind.
    1. A block copied 3+ times usually becomes a loop over a list or a shared helper. Tiny duplication (a few lines) is fine. *(from reviews)*

1. Code lives in the module that owns the concern. *(from reviews)*
    1. Generic code (clients, common components, `common/` folders) stays generic and doesn't learn about specific use cases.
    1. Imports flow from specific to generic, never sideways or upward. Production code never imports test code.
    1. Split a unit that does two jobs, but don't create single-use trivial wrappers or files that add nothing.

1. No dead code. Remove unused params, props, exports, debug prints, commented-out code, resolved TODOs, and comments the change made stale. Don't build for hypothetical future needs. *(from reviews)*

1. Use named constants or enums, not magic strings or numbers. *(from reviews)*

1. Types are precise: no `Any`, no needless optionals or `Partial`, no `as` casts (use type guards or asserts). Annotate function params and returns; skip annotations on locals that are obviously typed. *(from reviews)*

1. Prefer simple control flow: early returns, merged duplicate branches, named compound conditions, idiomatic `map`/`filter`/`some`, walrus, direct function references. *(from reviews)*

1. File layout: imports, then constants, then functions. *(from reviews)*

1. If you're going to change existing code in a stylistic way (as opposed to a semantic way), you should have a good reason. Often, we should leave code alone (even if we can shorten it/add context/improve it) in the interest of focusing only on necessary changes.

1. Comments should be full, grammatical english sentences.
    1. Comment the non-obvious *why* (and link the ticket or source). Don't narrate what the code does. *(from reviews)*

## Naming
1. Consistent from file to file. This includes variable/function/type/file names.
1. A good name is explicit and hard to confuse with something else.
    1. **You should analyze all variable/method/class in the files touched by this PR. None of them should be similar enough to cause confusion.**
    1. The name matches the return type and behavior (`countX` returns a number, `xById` for maps). No generic words (`data`, `result`, `info`, `helper`, `shared`). Verbose is fine if it removes ambiguity. *(from reviews)*
1. Variables that are a list should be named as a plural, i.e. goal vs goals.
    1. Don’t append “_list” to a variable name.
1. In general do not embed the type of the variable in the variable name unless absolutely necessary to disambiguate it from other variables.
1. Boolean variables should start with a word that indicates its a boolean e.g is/can/has/should
1. Shorter names are preferred if possible, but not at the expense of comprehension or readability.
1. Function names should generally be a verb e.g `update_this`, `get_that`, `send_request`

## Functions
1. If the params to a function are not obvious, consider using a dict so that the keys are more self-documenting.

## Testing
1. All code changes require unit and integration testing. When tests are not included, this is considered an exception, and should have included justification.
    1. Cover each branch, enum value, error path, and edge case (null/0/empty/no-match). For bug fixes, write the failing test first. *(from reviews)*
    1. Never delete or weaken an existing test or assertion without a stated reason. *(from reviews)*
1. Unit tests should test one thing and one thing only.
1. Prefer many smaller unit tests over one large unit test.
1. Unit tests should be exhaustive.
1. Unit tests should be independent of each other, and should be enforced by test plugins - e.g random ordering of tests.
1. Tests should not be able to succeed accidentally. Put another way, if there is a way to update the code, such that the code is now broken but the test still passes, the test is a bad test.
    1. Assert exact values (strings, args, contents), not lengths, `isDefined`, or `assert_called_once()`. Assert the before-state. Guard against loops over empty collections that assert nothing. Never compute the expected value with the code under test. *(from reviews)*
    1. Paired values must differ (buys ≠ sells, add ≠ update, min ≠ max) so swapped logic fails. *(from reviews)*
1. Avoid tests that just test the value of a hardcoded const, or the output of a factory.
1. Test the high-level entry points thoroughly. Put each behaviour's assertions at the highest layer that exercises it.
1. Keep only a few unit tests for leaf helpers. Add a leaf test only for logic that is hard to reach from above, such as time-window boundaries or parsing edge cases.
1. Don't re-test the same behaviour at every layer. Testing a leaf, then the function that calls it, then the function above that, checks the same thing several times.
1. Don't test obvious pass-through behaviour, such as checking that parameters are forwarded to an underlying request, query or call.
1. Don't add a test just because a function exists.
1. Don't write separate "logs X" and "raises X" tests when one test can check both. Apply this thinking generically.
1. Tests should generally not rely on complex global data, because once multiple tests rely on it, any change to the data cascades into other tests. Instead, have each test generate the data it needs, and create helpers to make it succinct.
1. Similarly, each test should define the data that is relevant to the test, to make it self-documenting.
    1. A constant used by only one test lives inside that test. *(from reviews)*
1. In general don't test logging, unless it is a significant part of the logic. Logging an error (which raises a ticket) counts as significant, so assert it.

## PRs
1. Diffs are scoped: no unrelated changes. PRs are complete, tested slices, not partial features spread across PRs. *(from reviews)*
