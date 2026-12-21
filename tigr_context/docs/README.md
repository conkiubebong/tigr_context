# tigr_context

Context service for TigrAI (task R02): session context as versioned, immutable
`ContextSnapshot`s, read through scoped Refs under a budget, so no node receives the full
history.

The store is **in-memory and single-process**. It is a reference implementation: nothing is
persisted or replicated, ids are unique per store, and lookups are linear. Its types and
error codes are the ones a networked store would expose.

## Model

- `create` makes revision 1 of a lineage `(caller.tenant, request_id)`. The input text is
  stored as a content-addressed blob and named by `original_ref`.
- `append_evidence`, `add_dependency` and `compact` each make a **new** snapshot with
  `revision + 1`. They copy the prior Refs (ids, digests, lengths) but not the bytes those
  Refs name. Only the head revision can be derived from; otherwise the call fails with
  `INVALID_INPUT/context.stale_revision`.
- Stored snapshots are JSON bytes. `get` returns a freshly decoded copy whose
  `snapshot_digest` has been re-checked. Changing that copy never changes the store.
- `snapshot_digest` is `sha256(canonical(snapshot without snapshot_digest and without
  spans[].labels[].score))`, as wire.md section 4 specifies.

## Retrieval and budgets

`retrieve(caller, ContextQuery{snapshot_id, revision, ref_ids, budget})` returns excerpts of the
selected Refs. The selection is either the listed `ref_ids` (at most 64, all inside that
snapshot) or, when the list is empty, `original_ref`, then the evidence newest first, then the
summaries newest first.

The reply holds at most `min(budget.max_bytes, store.max_reply_bytes)` bytes and at most
`budget.max_tokens` estimated tokens. The estimate is `ceil(bytes / 4)`, a placeholder that
needs no tokenizer.

When the selection does not fit, the policy decides what happens:

- `BUDGET_REJECT` returns `OVERFLOW/context.budget` with no excerpts, and sets `bytes_needed`.
- `BUDGET_TRUNCATE` returns whole excerpts while they fit. The first one that does not fit is
  cut back to a code-point boundary and marked `truncated`, and the rest are dropped. The
  reply's `truncated` is set.

`read_ref` pages through a single Ref from a code-point-aligned offset.

## Compaction (placeholder)

`compact(caller, id, keep_last, per_ref_bytes, now)` folds every evidence Ref except the newest
`keep_last` into one summary Ref. The summary is deterministic text, not a model summary:

```
[compacted r<rev>: <k> refs]
<ref_id>: <first per_ref_bytes bytes, cut to a code point>
...
```

## Retention

`sweep(now, RetentionPolicy{max_age_ms, keep_revisions})` deletes a snapshot when it is older
than `max_age_ms` (-1 turns the age check off) or is not among the newest `keep_revisions` of
its lineage. A snapshot is never deleted while it is pinned (`pin`/`unpin`, counted) or while it
is its lineage's head. After that, blobs that no remaining snapshot references are freed.

## Tenant isolation

Every call takes a `Caller`, which holds the tenant from the authenticated session and its
permissions (`context.read`, `context.write`).

- Asking for another tenant's snapshot fails with `PERMISSION/context.scope`. It is refused,
  not filtered out.
- A Ref id that is not in the addressed snapshot fails with `PERMISSION/context.ref_scope`.
- Blobs are deduplicated only within a tenant.
- Lineages are keyed by tenant, so `head(B, "req-1")` never reaches tenant A's `req-1`.

Excerpt text is untrusted data.

## Tests

`powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1`
