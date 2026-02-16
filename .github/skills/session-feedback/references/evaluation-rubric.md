# Session Feedback Evaluation Rubric

Detailed scoring criteria for evaluating AI-assisted development sessions.

## Scoring Scale

Each dimension uses a three-tier rating that maps to a percentage of its maximum weight:

| Rating | Score Multiplier | Description |
|--------|-----------------|-------------|
| **Excellent** | 100% | Consistently demonstrates best practices |
| **Good** | 65% | Partially demonstrates best practices; room for improvement |
| **Needs Work** | 30% | Significant gaps; improvement is critical |

**Example**: Prompt Quality (weight 25%) rated **Good** → 25 × 0.65 = **16.25** → round to **16/25**

---

## Dimension 1: Prompt Quality (25%)

### Excellent (25/25)

- Prompts reference specific files, design docs, or requirements by name
- Prompts include constraints (e.g., "use Java 25 records", "no preview features")
- Desired outcome is stated clearly ("create a plan", "implement step 3", "add unit tests")
- Context is self-contained — AI rarely needs to ask clarifying questions
- User provides examples or templates when helpful

**Evidence to look for:**
- `#file:` references in prompts
- Mentions of specific classes, methods, or design doc sections
- Explicit acceptance criteria in the prompt

### Good (16/25)

- Prompts are understandable but sometimes lack specificity
- Some context is provided but AI occasionally asks for clarification
- Outcomes are implied rather than explicitly stated
- Constraints are partially mentioned

### Needs Work (8/25)

- Prompts are vague (e.g., "fix it", "make it work", "do the thing")
- No file or doc references provided
- AI must ask multiple follow-up questions to understand intent
- No constraints or acceptance criteria given

---

## Dimension 2: Planning & Specification (20%)

### Excellent (20/20)

- User requests a plan/spec before implementation begins
- Plan is reviewed, discussed, and refined before proceeding
- Work is broken into logical, sequenced steps
- Plan document is persisted (e.g., `docs/{spec}/plan.md`)
- User references the plan during implementation

**Evidence to look for:**
- Plan documents in `docs/` directory
- "Create a plan first" or "let me review before starting" in prompts
- Step-by-step implementation following a documented order

### Good (13/20)

- Some planning occurs but is informal or partial
- Implementation starts before plan is fully reviewed
- Steps are loosely defined

### Needs Work (6/20)

- No planning phase; implementation starts immediately
- No plan document created
- Work is ad-hoc with no clear sequencing

---

## Dimension 3: Iterative Refinement (20%)

### Excellent (20/20)

- User reviews AI output and requests specific improvements
- Multiple rounds of refinement for complex tasks
- User catches errors, edge cases, or style issues
- Feedback is specific ("change X to Y because Z")
- User verifies fixes after requesting them

**Evidence to look for:**
- Multiple interaction rounds per task
- Specific change requests (not just "looks wrong")
- Verification commands run after fixes

### Good (13/20)

- Some review and iteration occurs
- Most outputs accepted after one round
- Occasionally catches issues but doesn't always verify fixes

### Needs Work (6/20)

- Outputs accepted without review
- No iteration or refinement requested
- Errors discovered much later (in build/test) rather than during review

---

## Dimension 4: Decision Documentation (15%)

### Excellent (15/15)

- Key architectural and design decisions are explicitly discussed
- Rationale is provided for choices made
- Alternatives are considered and trade-offs evaluated
- Decisions are logged or documented (decisions.log or in plan docs)

**Evidence to look for:**
- Decision tables in session reports or plan docs
- "Why did you choose X over Y?" discussions
- Entries in `decisions.log`
- Trade-off analysis in prompts or responses

### Good (10/15)

- Some decisions documented but missing rationale or alternatives
- Key choices noted in passing but not formally captured

### Needs Work (5/15)

- Decisions made without explanation
- No documentation of why particular approaches were chosen
- Alternatives never discussed

---

## Dimension 5: Testing & Verification (20%)

### Excellent (20/20)

- Tests requested as part of implementation (not as an afterthought)
- Build and test commands run after each implementation step
- Test failures analyzed, root-caused, and fixed
- Coverage and edge cases considered
- Integration and unit tests both present

**Evidence to look for:**
- "Include tests" in implementation prompts
- `./gradlew test` or equivalent run multiple times in commands.log
- Test failure → fix → re-test cycles
- Test files created alongside source files

### Good (13/20)

- Tests added but not for every component
- Build/test run at least once
- Some failures addressed but not all edge cases covered

### Needs Work (6/20)

- No tests written or requested
- Build/test never run, or failures ignored
- AI-generated code not verified at all

---

## Calculating the Overall Score

```
Overall = (Prompt × 0.25) + (Planning × 0.20) + (Refinement × 0.20) 
        + (Decisions × 0.15) + (Testing × 0.20)
```

Normalize each dimension to its maximum weight before summing.

| Overall Score | Interpretation |
|---------------|----------------|
| 85-100 | **Expert** — Excellent AI collaboration habits |
| 65-84 | **Proficient** — Solid workflow with room to polish |
| 45-64 | **Developing** — Key areas need focused improvement |
| Below 45 | **Beginner** — Significant workflow changes recommended |

---

## Suggestion Categories

When generating actionable suggestions, categorize them:

| Category | Focus |
|----------|-------|
| **Prompt Engineering** | Better prompts → better AI output |
| **Workflow Structure** | Planning, sequencing, and organization |
| **Quality Assurance** | Testing, verification, and review habits |
| **Knowledge Capture** | Documenting decisions and rationale |
| **Efficiency** | Reducing unnecessary iterations and rework |
