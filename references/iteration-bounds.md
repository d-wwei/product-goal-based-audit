# Iteration Bounds — Phase 7 (Verify)

## 5 Termination Rules

Evaluate these rules **in order** after each round. First match wins.

### 1. SUCCESS
- **Condition**: Score >= 90% AND 0 CRITICAL FAIL AND score stable (change <= +/-2%) for 2 consecutive rounds.
- **Action**: Exit loop.
- **Report**: "Audit passed. Grade A confirmed across 2 stable rounds."

### 2. ROLLBACK
- **Condition**: Score drops for 2 consecutive rounds (Round N < Round N-1 < Round N-2).
- **Action**: STOP immediately. Do not attempt further fixes.
- **Report**: "Score declining. Last fix round may have introduced regressions. Recommend: revert to Round N-2 state, re-audit, try a different approach."

### 3. STABILITY
- **Condition**: Score change <= +/-2% for 3 consecutive rounds, regardless of grade.
- **Action**: Exit loop.
- **Report**: "Score plateaued at [X]% ([Grade]) for 3 rounds. Remaining issues may require architectural changes beyond automated fixes."

### 4. MAX_ROUNDS
- **Condition**: 5 rounds completed.
- **Action**: Exit loop.
- **Report**: "Maximum 5 rounds reached. Current score: [X]% ([Grade]). [N] issues remain unresolved. Recommend manual review of remaining items."

### 5. USER_OVERRIDE
- **Condition**: User explicitly requests "continue beyond round 5" or "skip rollback check."
- **Constraint**: Must be an explicit user instruction. The agent must never auto-continue or auto-skip.
- **Action**: Resume loop with the overridden rule disabled. Log the override.

## Regression Detection

After each round, compare every expectation against its previous result:

| Status       | Definition                                    | Priority     |
| ------------ | --------------------------------------------- | ------------ |
| FIXED        | Was FAIL or WARN, now PASS.                   | Normal       |
| IMPROVED     | Was FAIL, now WARN (better but not resolved). | Normal       |
| REGRESSED    | Was PASS or WARN, now FAIL.                   | **Elevated** |
| PERSISTENT   | Same result as previous round (still failing).| Normal       |
| UNCHANGED    | Same result as previous round (still passing).| Normal       |

**Rule**: Regressions take priority over persistent failures in the next fix round. A fix that introduces regressions is a net negative — flag it for revert consideration.

## Iteration History Table

Maintain this table across all rounds:

```
Round | Date       | Score  | Grade | Fixed | Regressed | Net Change
------+------------+--------+-------+-------+-----------+-----------
  0   | 2026-04-10 | 41.3%  | D     |   -   |     -     |     -
  1   | 2026-04-11 | 78.6%  | C     |  14   |     1     |   +13
  2   | 2026-04-11 | 93.1%  | A     |   6   |     0     |    +6
  3   | 2026-04-12 | 93.8%  | A     |   1   |     0     |    +1
  4   | 2026-04-12 | 94.0%  | A     |   0   |     0     |     0
→ Terminated: SUCCESS (stable >= 90% for 2 rounds, 0 CRITICAL)
```

**Fixed** = expectations that changed to PASS this round.
**Regressed** = expectations that changed to FAIL this round.
**Net Change** = Fixed minus Regressed.
