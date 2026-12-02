# Filled handoff example

Read when writing a first handoff or unsure where content belongs. Values are illustrative.

```
Session type: DELEGATED
Role: builder
Task: Add cursor pagination to the GET /orders endpoint so clients can page through large order lists.
Scope: In: src/api/orders.ts, src/api/orders.test.ts. Out: other endpoints, database schema, client code.
Done criteria: (1) Requests accept `cursor` and `limit` (default 50, max 200). (2) Responses include `nextCursor`, or null on the last page. (3) Tests cover first, middle, last, and invalid-cursor pages. (4) The full API test suite, lint, and type check pass; report each with its result.
Constraints: Edit only in-scope files; match existing style. Do not start subagents. Do not commit. Report progress to .agents/work/orders-pagination/task-2-report.md.
Context: Orders sort by (created_at, id); the cursor must encode both. Known issue: duplicate rows when timestamps tie.
Contract ref: specs/changes/orders-pagination/
```

A reviewer handoff uses `Role: reviewer`, points `Task:` at the diff path, keeps the same done criteria, and adds the lenses to apply in `Constraints:`. A researcher handoff asks factual questions in `Task:` and leaves out the feature goal when it could bias the answer.
