# tigr_context

TANN v1 context service for TigrAI (R02). It keeps session context as versioned, immutable
`ContextSnapshot`s and `Ref`s, as defined in `contracts/v1/wire.md` section 4. On top of those
it provides scoped retrieval bounded by a budget, placeholder compaction, retention with pins,
and tenant isolation.

The store is **in-memory and single-process**; it is the reference implementation.

- API and rules: [tigr_context/docs/README.md](tigr_context/docs/README.md)
- Source map: [tigr_context/MODULE_MAP.md](tigr_context/MODULE_MAP.md)

```
daomai run --path . --path tests --path E:\github\tigr_wire --path E:\github\tigr_sha256 tests/test_context.tg
powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1
```

This is a local repository. It has not been released or installed.
