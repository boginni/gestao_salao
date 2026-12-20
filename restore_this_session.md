# Restore this session

Session id: `620a58ed-4c92-46c2-a381-c60720e56daf`

```bash
claude --resume 620a58ed-4c92-46c2-a381-c60720e56daf
```

This session brought in the new `architecture_lints` rules (see
`lint_implementation.md`). Worth discussing:

- the `name_what_it_is` setter bug
- `GetIt i` against `avoid_one_letter_names`
- `AuthSessionStoragesStore` against `data_store_holds_state`
- whether and how to do the `doc_comment_shape` pass over about 148 docs

Nothing is committed.
