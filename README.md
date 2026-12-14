# Code0 product challenge

**Author:** Hariharan S · **Date:** 14 December 2026

A hands-on evaluation of [Code0 (CodeZero) by Frigga Labs](https://marketplace.visualstudio.com/items?itemName=frigga.code0), version 2.3.2. It covers where developers struggle with unfamiliar codebases, twelve ways Code0 could help more, three feature proposals and a full PRD for the strongest one.

## Documents

| # | Deliverable | File |
| --- | --- | --- |
| 1 | Product experience report | [docs/01-overview-and-experience-report.pdf](docs/01-overview-and-experience-report.pdf) |
| 2 | GitHub repository explored | [umami-software/umami](https://github.com/umami-software/umami) at `71b7be5` (details in document 1) |
| 3 | 12 improvement opportunities, prioritised, with a roadmap | [docs/02-opportunities.pdf](docs/02-opportunities.pdf) |
| 4 | Three feature proposals | [docs/03-feature-proposals.pdf](docs/03-feature-proposals.pdf) |
| 5 | PRD: Context Health, with user flows and wireframes | [docs/04-prd-context-health.pdf](docs/04-prd-context-health.pdf) |
| 6 | Code0 usage reflection, five examples | [docs/05-usage-reflection.pdf](docs/05-usage-reflection.pdf) |

## Key findings

- **Fast and private.** Code0's local indexer mapped umami (1,821 source files) in about 2 seconds, and only the code map leaves the machine.
- **Silent gaps.** The map missed 73% of internal imports, because TypeScript `@/` path aliases are not read. It also found none of the 147 Next.js API routes or the 29 Prisma models, and still reported success.
- **Confident, wrong answers.** Code0 records 1 dependent for `src/lib/request.ts`; 182 files import it.
- **Activation friction.** Every view sits behind sign-in, the Safari sign-in never reached VS Code, and sharing a repo showed errors before a silent retry succeeded.

The strongest proposal, **Context Health**, makes index coverage visible, offers one-click fixes and passes a confidence signal to the coding agent.

## Repository layout

```
docs/       the five submission documents (PDF)
assets/     screenshots of Code0 taken during testing
analysis/   a script that reproduces the umami measurements
```

## Reproducing the measurements

See [analysis/README.md](analysis/README.md). In short: index umami with Code0's bundled indexer, then run

```bash
analysis/verify-umami.sh path/to/umami path/to/code0-catalog.db
```
