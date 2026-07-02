# Fragment format

`conf/fragments.json` is the only input the builder needs. The top level object
holds an optional `output` path and a `fragments` array.

## Keys

- `output` - default destination for the rendered file, used when `--output`
  is not passed on the command line.
- `fragments` - non-empty array of fragment objects.
- `name` - short identifier, unique per file, printed in the render header.
- `order` - integer sort key. Lower numbers appear first in the output.
- `enabled` - boolean, defaults to `true`. Disabled fragments are listed but
  never written.
- `lines` - array of literal ssh_config lines, joined with newlines.

## Ordering rules

Fragments are sorted numerically by `order`, so `9` comes before `10`. Two
fragments may not share an order value; `--check` reports the conflict and the
build stops before touching the output file.

## Rendering

Each enabled fragment is preceded by a comment naming the fragment and its
order. The header records the tool version and the config path, which makes
generated files easy to trace back to the source fragment list.

## Validation

`--check` rejects empty fragment lists, duplicate names, duplicate orders,
non-integer orders and configs where every fragment is disabled. The exit code
is `0` on success and `1` on a validation error.
