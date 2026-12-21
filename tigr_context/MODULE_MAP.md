# Module map

Distribution `tigr_context`. Original code (MIT); no upstream port. Implements the context part
of TANN contract set 1.0.0: `TigrAI/contracts/v1/wire.md` section 4 (ContextSnapshot, Ref) and
the CONTEXT_GET / CONTEXT_REPLY content of section 3, with common.md sections 2, 4 and 5 for
Id/Digest syntax, errors and canonical digests. User documentation: [docs/](docs/README.md).

## Source ownership

| Import | Source | Imports outside the package |
| --- | --- | --- |
| `tigr_context.hash` | `hash.tg` | `sha2._core256` (tigr_sha256), `tigr_wire` |
| `tigr_context.snapshot` | `snapshot.tg` | `tigr_wire` |
| `tigr_context.store` | `store.tg` | `tigr_wire` |
| `tigr_context` | `__init__.tg` | re-exports the three above |

## Capabilities

| Capability | Public API |
| --- | --- |
| wire.md 4 shapes, JSON encode/decode, digest (scores excluded) | `Ref`, `Span`, `Label`, `SnapHead`, `ContextSnapshot`, `snapshot_to_json`, `snapshot_from_json`, `snapshot_digest`, `verify_snapshot` |
| Versioned immutable snapshots | `ContextStore.create`, `append_evidence`, `add_dependency`, `get`, `head` |
| Scoped, bounded retrieval | `ContextQuery`, `Budget`, `ContextStore.retrieve`, `ContextStore.read_ref`, `ContextReply`, `Excerpt` |
| Placeholder compaction | `ContextStore.compact` |
| Retention with pins | `RetentionPolicy`, `ContextStore.pin`, `unpin`, `sweep`, `SweepReport` |
| Tenant isolation | `Caller` (tenant + permissions), checks in every `ContextStore` call |
| Leak-free one-shot SHA-256 | `sha256_hex_bytes`, `canonical_sha256` |

## Dependencies

tigr_wire (local checkout, not released), tigr_sha256 (`sha2` package).
