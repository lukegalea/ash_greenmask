<!--
SPDX-FileCopyrightText: 2026 Luke Galea

SPDX-License-Identifier: MIT
-->

# Generation, configuration and determinism

Reference for [AshGreenmask](../README.md).

## Generation and the drift gate

```console
$ mix ash_greenmask.gen.config             # writes greenmask.yml — commit it
$ mix ash_greenmask.gen.config --check     # CI: fails when the YAML drifted
```

Generation is **refuse-by-default**:

- a `sensitive?` attribute with neither `transform` nor `keep` is an error
  naming the resource, the attribute and the reason;
- with `strict?: true`, so is a postgres resource with a `sensitive?`
  attribute and no `greenmask` block at all (without it, such a resource is
  not looked at — the v0.1 behaviour, kept as the default for existing hosts);
- a transformer outside the closed mapping (`AshGreenmask.Catalogue`) is an
  error at compile time;
- a transformer that cannot target the attribute's type is an error at compile
  time.

## Configuration

```elixir
config :ash_greenmask,
  strict?: true,     # refuse a stored sensitive resource with no block (--strict)
  layout: :config,   # render the `dump` section greenmask reads (--layout config)
  default_schema: "public"  # where a resource with no `schema` in its postgres block lives
```

Domains come from `--domain`, else `config :ash, :domains`, else the host
app's own `config :my_app, ash_domains: [...]`.

The `:config` layout renders the `dump` section of a greenmask config: the
transformations, the `exclude_data` tables under
`pg_dump_options.exclude-table-data`, and `no-blobs` (large objects stay out
of the copy). The pipeline adds `common`, `storage` and the connection
(`DUMP_PG_DUMP_OPTIONS_DBNAME`), never this file. The default `:fragment`
layout is the v0.1 top-level `transformation` list, which greenmask does not
read on its own.

## Determinism

Referential continuity is greenmask's `Hash` engine: SHA-3 with
`GREENMASK_GLOBAL_SALT` — same input, same output, identical parameters on two
columns yield identical values. `Hash` targets `text` and `varchar` only; a
`uuid` key is made deterministic with `random_uuid` and `engine: "hash"`. The salt is key material, env-injected at dump
time, never in the repo and never in the generated config.
