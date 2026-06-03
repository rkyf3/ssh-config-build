# ssh-config-build

Builds a single `ssh_config` from ordered host fragments kept in JSON. Fragments
are sorted by their `order` value and disabled entries are skipped.

```sh
bin/ssh-config-build --config conf/fragments.json --output build/ssh_config
```
