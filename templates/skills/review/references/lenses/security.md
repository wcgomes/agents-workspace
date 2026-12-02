# Security lens

- Trust boundaries: every input that crosses one is validated where it enters.
- Secrets: none in code, logs, errors, or client-visible output.
- Authorization: each changed action checks the caller's permission, not only authentication.
- Injection: queries, shell commands, paths, and templates built from input.
- Failure paths: errors fail closed and leak no internals.
