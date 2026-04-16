# Fix Dependency Graph — Phase 6 (Prescribe)

## Fix Prompt Schema

Every fix prompt must declare its dependency and conflict metadata:

```yaml
fix_id: Fix-003
depends_on: [Fix-001, Fix-002]
conflicts_with: [Fix-004]
reason: "Fix-003 refactors the auth module that Fix-001 restructures and Fix-002 types. Fix-004 touches the same auth middleware file."
```

| Field            | Required | Description                                                  |
| ---------------- | -------- | ------------------------------------------------------------ |
| `fix_id`         | Yes      | Unique identifier (Fix-NNN)                                  |
| `depends_on`     | Yes      | List of Fix-IDs that must complete before this fix. Empty if none. |
| `conflicts_with` | Yes      | List of Fix-IDs that touch the same files/functions. Empty if none. |
| `reason`         | Yes      | Why each dependency or conflict exists.                      |

## Topological Sort Algorithm

1. **Build graph**: Create a directed edge from each dependency to the fix that depends on it (Fix-001 -> Fix-003 means Fix-001 must run first).
2. **Detect cycles**: Walk the graph. If any node is visited twice in the same traversal path, report: *"Circular dependency detected between [list]. Requires manual resolution."* Stop scheduling.
3. **Assign rounds**:
   - Round 1: All fixes with zero unresolved dependencies.
   - Round N: All fixes whose dependencies are entirely in Rounds 1 through N-1.
   - Repeat until all fixes are assigned.
4. **Parallel safety**: Fixes within the same round have no dependency edges between them and can be applied in parallel — unless they conflict.

## Conflict Resolution Strategy

1. When two fixes are in `conflicts_with` of each other, they **cannot run in parallel** even if in the same round.
2. Apply the **higher-priority fix first** (priority = severity of the issue it addresses: CRITICAL > HIGH > MEDIUM > LOW; ties broken by lower Fix-ID).
3. The lower-priority fix must **adapt to the post-state** left by the higher-priority fix. The agent re-reads the affected files before generating the lower-priority patch.
4. Document the resolution in the prescription output:
   ```
   Conflict: Fix-002 <-> Fix-004 (both modify src/auth/middleware.ts)
   Resolution: Fix-002 (CRITICAL) applied first. Fix-004 (MEDIUM) re-generated against updated file.
   ```

## Example: 3-Round Execution

```
Fix-001  [no deps]           → Round 1
Fix-002  [no deps]           → Round 1
Fix-003  [depends_on: 001]   → Round 2
Fix-004  [depends_on: 001]   → Round 2  ⚠ conflicts_with: Fix-003
Fix-005  [depends_on: 003, 004] → Round 3
```

**Execution plan:**

| Round | Fixes           | Notes                                                        |
| ----- | --------------- | ------------------------------------------------------------ |
| 1     | Fix-001, Fix-002 | Parallel-safe. No conflicts.                                |
| 2     | Fix-003, then Fix-004 | Conflict: both modify `src/auth/middleware.ts`. Fix-003 (HIGH) applied first. Fix-004 (MEDIUM) re-generated after. |
| 3     | Fix-005         | Depends on both Round 2 fixes.                               |
