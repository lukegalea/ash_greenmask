<!--
SPDX-FileCopyrightText: 2026 Luke Galea

SPDX-License-Identifier: MIT
-->

# AshGreenmask

<!-- package-card:overview:start -->

Generate a greenmask config from your Ash resources, so a copy of production data is transformed by rules written beside each attribute.

- **Status:** early. 0.x and git only.
- **On the [spectrum](https://github.com/lukegalea/ash_enterprise/blob/main/docs/manifesto/08-models-observe-declarations-decide.md#the-spectrum):** a rule, a decision table or a constraint. A person writes the rule for each attribute. Nothing guesses it.
- **Where it fits:** [the domain map](https://github.com/lukegalea/ash_enterprise/blob/main/docs/DOMAIN-MAP.md).

<!-- package-card:overview:end -->

## The idea in thirty seconds

Add `AshGreenmask.Resource` to a resource's `extensions` and say how each attribute may leave
production:

```elixir
greenmask do
  # One transform per attribute that may leave production transformed.
  transform :email, :random_email
  transform :phone, :masking, type: :tel
  transform :notes, :cmd, program: "notes-shaper", driver: :json

  # The only way through unchanged, and it says why. The `because:` string
  # lands verbatim in the generated config's header — the residuals manifest.
  keep :organization_id, because: "tenant key; a copy without it cannot be scoped"
end
```

Then generate the [greenmask](https://github.com/GreenmaskIO/greenmask) config, commit it, and let
CI check it:

```elixir
# config/config.exs
config :ash_greenmask, layout: :config
```

```console
$ mix ash_greenmask.gen.config             # writes greenmask.yml
$ mix ash_greenmask.gen.config --check     # fails when the YAML has drifted
```

Set the layout: the default, `:fragment`, writes a bare list of transformations that greenmask does not read on
its own. With `:config` you still add the `common`, `storage` and connection settings yourself.

A table that no value transform can make safe (a hash-chained ledger, a view) copies its schema and
none of its rows, with `exclude_data because: "..."`.

## Why generate it

A hand-written masking file goes stale when a column is added or renamed. The resource model already
knows which attributes are `sensitive?`, their types, and which table and column each maps to. Here
that is the one place the rule is written, and a `sensitive?` attribute without a rule stops
generation.

## Installation

```elixir
def deps do
  [
    {:ash_greenmask, github: "lukegalea/ash_greenmask"}
  ]
end
```

- Elixir 1.20 or later, Ash 3.39 or later, and `ash_postgres` 2.x.
- Generation needs no database. Running the dump needs greenmask itself, which you install.

## Works with

<!-- package-card:works-with:start -->

| With | You get | How it arrives | Where they join |
|---|---|---|---|
| `ash_postgres` | Each rule resolves to its real schema, table and column. | required dependency | [code](lib/ash_greenmask/generator.ex) |

<!-- package-card:works-with:end -->

## What it adds

<!-- package-card:surfaces:start -->

| Surface | Kind |
|---|---|
| [`greenmask do … end`](lib/ash_greenmask/resource.ex) | DSL: `transform`, `keep` and `exclude_data` |
| [`mix ash_greenmask.gen.config`](lib/mix/tasks/ash_greenmask.gen.config.ex) | mix task: write the config, or check it for drift |
| [The transformer catalogue](lib/ash_greenmask/catalogue.ex) | the closed list of transforms and the types each accepts |

<!-- package-card:surfaces:end -->

## See it working

<!-- package-card:journeys:start -->

A worked example that CI runs: [`test/ash_greenmask/generator_test.exs`](test/ash_greenmask/generator_test.exs).

<!-- package-card:journeys:end -->

## What it does not do

<!-- package-card:limits:start -->

- It writes a config. It does not run greenmask, copy data or touch a database.
- It checks only attributes marked `sensitive?`. Everything else is copied unchanged.
- Unless strict mode is on, a resource with no `greenmask` block is not looked at, even if it has sensitive attributes.
- This is pseudonymisation, not proof of anonymity. Kept values and hashed keys can still identify people.
- The transformer list was checked against greenmask v0.2.23.
- Large objects are not transformed.

<!-- package-card:limits:end -->

## Guides

- [Generation, configuration and determinism](docs/generation.md): what is refused, the options,
  the two output layouts and the salt.
- [`usage-rules.md`](usage-rules.md): rules for editing a declaration or the catalogue.
- [ADR 0032](https://github.com/lukegalea/ash_enterprise/blob/main/docs/adr/0032-anonymization-config-is-generated.md):
  the decision, and [the plan](https://github.com/lukegalea/ash_enterprise/blob/main/docs/plans/ash-greenmask.md).

## Licence

[MIT](LICENSE).
