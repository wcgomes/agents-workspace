# Spec-Builder Templates

Copy these canonical structures verbatim; fill in. Use RFC 2119 (`MUST`/`SHOULD`/`MAY`).

## 1. proposal.md

```markdown
# Proposal: <title>

## Intent
<Why this change — the problem or opportunity. One to three sentences.>

## Scope
<What outcome is in scope. Reference affected domains/requirements.>

## Non-goals
<Explicit exclusions.>

## Approach
<Approach summary; expanded non-normative detail in design.md only under the overflow rule.>

## Decision index
- **<Decision>:** <conclusion + concise rationale; link to design.md section when expanded detail is needed>

## Clarifications
<!-- Include only material Q&A resolved during clarify; omit when there was no ambiguity. -->
- **Q:** <question>
  **A:** <answer + decision>
```

## 2. spec.md (DELTA — for a change)

Include only applicable sections. Source specs use the same Requirement/Scenario format under `## Requirements`, without delta wrappers.

```markdown
# Change Spec: <change-id>

## ADDED Requirements

### Requirement: <name>
<Outcome statement. RFC 2119 keywords as needed.>

#### Scenario: <name>
<!-- Software: Given/When/Then below. Non-software: replace with one acceptance line, e.g., "X delivered and stakeholder Y approves." -->
- Given <initial state>
- When <action>
- Then <observable outcome>

## MODIFIED Requirements

### Requirement: <name>
<Updated outcome statement.>

#### Scenario: <name>
<!-- Software: Given/When/Then below. Non-software: replace with one acceptance line, e.g., "X delivered and stakeholder Y approves." -->
- Given <initial state>
- When <action>
- Then <observable outcome>

## REMOVED Requirements

### Requirement: <name>
**Rationale:** <why removed>
```

## 3. tasks.md

Executable "how" for implementation handoffs: dependency order, `[P]` for parallelizable tasks that share no open decisions, paths per task, checkpoint per phase, and an executor per task: `main` for work the main session keeps (it depends on the planning conversation, integrates results, decides, needs the user, or is a small, localized change), with no tier because the main session runs on the user's model; `builder` when it is self-contained and large (several phases, many files, long output), with the routing tier it needs: `light` when done criteria are mechanically verifiable and no implementation decisions remain, `deep` for a design decision with a high, hard-to-reverse cost of error that the spec could not settle (name it in the task), `standard` otherwise. **Software:** write test → confirm failure → implement; checkpoint maps spec scenario to passing test.

```markdown
# Tasks: <change-id>

Readiness: `analyze` must pass before implementation; review runs `verify` against the persisted spec.

## Global constraints
- <project-wide requirement the spec implies for every task: version floor, naming rule, platform; one line each with exact values>

## Interfaces
- <task id> produces <exact signature, schema, or file> consumed by <task id>

## 1. <phase>
- [ ] 1.1 <task> [P] (path: file.ext) (executor: builder, tier: standard)
- [ ] 1.2 <task> (path: file.ext) (executor: main)

## Checkpoint
- [ ] verify <scenario from spec.md>

## 2. <phase>
- [ ] 2.1 <task> (path: file.ext)

## Checkpoint
- [ ] verify <scenario from spec.md>
```

## 4. design.md (conditional)

Create only under the overflow rule. Non-normative; guarantees stay in `spec.md`; omit valueless sections.

```markdown
# Design: <change-id>

## Approach
<Chosen approach and rationale. Alternatives considered.>

## Significant decisions
<Expanded rationale, alternatives, and trade-offs. Link each decision from proposal.md.>

## Flow
<Inputs → transformations → outputs. Diagram if useful.>

## Architectural boundaries
<Components, boundaries, and responsibilities when they need explanation. Keep actionable file/path inventory in tasks.md.>

## Migration and rollback
<Only when substantial sequencing, compatibility, or recovery reasoning needs expansion.>

## Security considerations
<Only when threat boundaries or mitigations need expanded reasoning. Normative guarantees remain in spec.md.>
```
