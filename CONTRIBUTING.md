# Help with C64 Atlas

You don't have to know how this repository works to report something. Tell us what is wrong, and we do the rest.

## Report something
| what | how |
|---|---|
| a fact or an example is wrong | [report an error](https://github.com/flemming-n-larsen/c64-ctx/issues/new?template=error.yml) |
| a subject is missing | [suggest a subject](https://github.com/flemming-n-larsen/c64-ctx/issues/new?template=subject.yml). [TOPICS.md](TOPICS.md) has those we know about |
| your work is used without your name, or you do not want it used | [correct a credit](https://github.com/flemming-n-larsen/c64-ctx/issues/new?template=credit.yml) |

The most useful report says how you know: a program, a manual with its page, or a real C64 with its chips.

## Change something yourself
1. Read [STYLE.md](STYLE.md). It says how a page is built and how facts are checked.
2. Make one change at a time: one subject for each pull request.
3. Run the checks for what you changed. They need [PowerShell 7](https://github.com/PowerShell/PowerShell), Java, Kick Assembler and VICE.

| changed | run |
|---|---|
| any text | `scripts/generate-routes.ps1`, then `scripts/audit.ps1` |
| code on a page | `scripts/test-code.ps1 -Path <page>` and `scripts/test-vice.ps1 -Path <page>` |
| a program in `examples/` | `scripts/test-vice.ps1 -Path <program>` |
| a picture | `scripts/pictures.ps1 -Path <program>` |

GitHub runs the audit for each pull request. The tests in VICE only run on a PC, so a maintainer runs them before the merge. If you cannot run them, say so in the pull request.

## What we ask for
- Every fact comes from a test or a primary source. An article that says the same is not enough.
- Nothing that is right gets lost. When a page goes away, its subject needs a new place.
- Code, graphics and music are your own, or have a license that allows them to be here. Say who made them in [ATTRIBUTION.md](ATTRIBUTION.md).
- What you add gets the same license as the rest: see [LICENSE](LICENSE).
- Work made with an AI agent is welcome when it has been tested in the same way. [AGENTS.md](AGENTS.md) is for the agent.
