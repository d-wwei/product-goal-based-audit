# Scoring Formula

## Weight Table

| Severity | Weight |
|----------|--------|
| CRITICAL | 3.0 |
| HIGH     | 2.0 |
| MEDIUM   | 1.0 |
| LOW      | 0.5 |
| INFO     | excluded from scoring |

## Result Multiplier

| Result | Multiplier | Points Earned |
|--------|-----------|---------------|
| PASS   | 1.0       | full weight   |
| WARN   | 0.5       | half weight   |
| FAIL   | 0.0       | zero          |
| INFO   | --        | excluded      |

## Score Calculation

```
earned = SUM(weight * multiplier) for each scorable expectation
possible = SUM(weight) for each scorable expectation
score = (earned / possible) * 100
```

If all expectations are INFO: report `"N/A -- no scorable expectations"` and skip grading.

## Conditional Severity Evaluation

When an expectation has a `Condition` field:
1. Evaluate the condition at runtime (e.g., check if sessions are active)
2. Apply the severity that matches the current context
3. If the condition cannot be evaluated, use the highest listed severity and flag `"[condition unevaluated]"`

The resolved severity determines the weight used in scoring.

## Grade Bands

| Grade | Raw Score | Additional Requirement |
|-------|-----------|----------------------|
| A     | >= 90%    | 0 CRITICAL FAILs    |
| B     | >= 75%    | 0 CRITICAL FAILs    |
| C     | >= 60%    | --                   |
| D     | >= 40%    | --                   |
| F     | < 40%     | --                   |

## CRITICAL Blocker Rule

**Any CRITICAL FAIL caps the effective grade at C maximum, regardless of raw score.**

Logic:
```
raw_grade = grade_from_score(score)
critical_fails = count(expectations WHERE severity == CRITICAL AND result == FAIL)

if critical_fails > 0 and raw_grade in [A, B]:
    effective_grade = C
    note = f"due to {critical_fails} CRITICAL FAIL(s)"
else:
    effective_grade = raw_grade
    note = ""
```

## Display Format

Always show both raw and effective when they differ:

```
Score: 87.0% (Raw: B | Effective: C due to 1 CRITICAL FAIL)
```

When they match:
```
Score: 92.3% | Grade: A
```

When no scorable expectations:
```
Score: N/A -- no scorable expectations
```

## Worked Example

| Expectation | Severity | Weight | Result | Earned |
|-------------|----------|--------|--------|--------|
| E-101       | CRITICAL | 3.0    | PASS   | 3.0    |
| E-201       | HIGH     | 2.0    | PASS   | 2.0    |
| E-301       | CRITICAL | 3.0    | FAIL   | 0.0    |
| E-401       | MEDIUM   | 1.0    | WARN   | 0.5    |
| E-501       | LOW      | 0.5    | PASS   | 0.5    |
| E-801       | INFO     | --     | PASS   | --     |

- Possible: 3.0 + 2.0 + 3.0 + 1.0 + 0.5 = 9.5
- Earned: 3.0 + 2.0 + 0.0 + 0.5 + 0.5 = 6.0
- Score: 6.0 / 9.5 * 100 = 63.2%
- Raw grade: C (>= 60%)
- CRITICAL FAILs: 1 (E-301)
- Effective grade: C (raw is already C, no cap needed)
- Display: `Score: 63.2% | Grade: C (1 CRITICAL FAIL)`

If E-301 had been PASS:
- Earned: 9.0, Score: 94.7%, Raw: A, CRITICAL FAILs: 0
- Display: `Score: 94.7% | Grade: A`
