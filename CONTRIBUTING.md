# Contributing to ApplyFlow

Look for issues labeled [good first issue](https://github.com/3bdul7akeem20/ApplyFlow/issues?q=is%3Aissue%20is%3Aopen%20label%3A%22good%20first%20issue%22) or [help wanted](https://github.com/3bdul7akeem20/ApplyFlow/issues?q=is%3Aissue%20is%3Aopen%20label%3A%22help%20wanted%22). Read the acceptance criteria and leave a short note about the change you want to make.

Discuss proposals in [Ideas](https://github.com/3bdul7akeem20/ApplyFlow/discussions/categories/ideas). The [support guide](SUPPORT.md) links to the bug and feature forms. Report security issues [privately](SECURITY.md).

1. Fork the repository, clone your fork and create a focused branch with `git switch -c fix/describe-the-change`.
2. Set up an isolated development checkout using the [development guide](docs/development.md). Keep live sending off and use fictional people, employers, files and correspondence.
3. Follow the existing API/service/task boundaries. Preserve user isolation, approval checks and supported workflows. Add regression coverage for changed behavior and document any user-visible change.
4. Run backend tests, Ruff and the frontend build. Run browser tests for review, tracking or UI changes. Include the exact commands and results in the pull request.
5. Use short imperative commits, such as “Preserve approval state after preview”. Push your branch to your fork, open a PR against the default branch, link the issue, and explain the behavior before and after.
6. A maintainer checks correctness, privacy, compatibility, test results and scope. Resolve review comments and rerun affected checks. Merge requires passing required checks and maintainer approval.

Keep secrets, real CVs, recipient lists, account IDs, screenshots of real workspaces and OAuth responses out of reports, tests and commits. Automation must respect the candidate’s consent, platform rules, deduplication and review. Spam or unauthorized submission features are outside the project scope.

Contribute only material you can license. Record origins and required notices for third-party code or assets. Contributions are accepted under the Apache License, Version 2.0 unless maintainers agree otherwise in writing. [Contributor guide](docs/contributing-guide.md) · [Code of conduct](CODE_OF_CONDUCT.md)
