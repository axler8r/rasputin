# Writing specs

A spec says what to build and how we will know it is done. In this factory
the spec is the input, so most of the quality comes from here. A precise spec
lets an agent build without asking; a vague one gets a confident wrong answer.

## Lifecycle

1. **Idea.** Draft it with an agent (`make spec-draft`). The agent asks
   questions, finds gaps and proposes examples and edge cases. You decide.
2. **Issue.** The draft becomes a GitHub issue from the *Spec* template.
3. **Agreed.** Once the open questions are answered, the spec is committed as
   `specs/<area>-<name>.md`. The file is the source of truth; the issue links
   to it.
4. **Acceptance first.** Acceptance tests are written from the spec before the
   code, by a different session from the builder, ideally a different model.
5. **Build.** The builder implements against the spec and the acceptance tests,
   and may not change either.
6. **Change.** If a spec turns out to be wrong, change it deliberately in its
   own pull request. Never weaken a criterion to make a check pass.

## Anatomy

| Section               | Contents                                                                          |
| --------------------- | --------------------------------------------------------------------------------- |
| Purpose               | One or two sentences: what and why                                                |
| Behaviour             | Numbered criteria with an area prefix (`CORE-01`, `CLI-03`), each one testable    |
| Examples              | Tables of input and expected result. For a calculator they do most of the work.   |
| Errors and edge cases | What must happen, and what must **not** happen                                    |
| Non-goals             | What this deliberately doesn't do                                                 |
| Open questions        | Must be empty before the spec is agreed                                           |
| Acceptance            | Which tests check it, run by which `make` target                                  |

## Rules of thumb

- Every criterion must be checkable by a test. If it can't be, rewrite it or
  turn it into an example.
- Where exact output matters (messages, help text, formatting), give the exact
  text.
- Examples beat prose. Include the boring cases and the nasty ones.
- Decide ambiguity in the spec, not in the code.
- Keep specs small: one capability per spec.
- A spec is done when a fresh agent can implement it without asking you
  anything.

## A taste

> **CORE-02 Addition.** With at least two numbers on the stack, `+` replaces
> the top two with their sum.
>
> | Input     | Stack after                          |
> | --------- | ------------------------------------ |
> | `3 4 +`   | `7`                                  |
> | `1 2 3 +` | `1 5`                                |
> | `5 +`     | `5`, with the error *stack underflow* |

Whether an error leaves the stack unchanged, as in the last row, is exactly
the kind of decision a spec has to make explicitly.
