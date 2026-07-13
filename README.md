# ssh-config-build

Builds a single `ssh_config` from ordered host fragments kept in JSON. Fragments
are sorted by their `order` value, disabled entries are skipped, and the result
is written atomically so a half written file never lands in `~/.ssh`.

```sh
bin/ssh-config-build --config conf/fragments.json --output build/ssh_config
```

Inspect the fragment list or validate the config without writing anything:

```sh
bin/ssh-config-build --list
bin/ssh-config-build --check
```

Run the tests with `tests/run-tests.sh`.
