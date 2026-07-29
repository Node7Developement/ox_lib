# NODE7 recipe installation

Use the included startup order without duplicating ACE rules elsewhere:

```cfg
ensure node7-console-brand
exec @ox_lib/permissions.cfg
ensure ox_lib
ensure node7-core
```

The resource must remain named `ox_lib`. `node7-core` starts after it because NODE7 framework resources consume the standard ox_lib API.

The recipe package contains:

- `recipe/ox_lib.yaml`
- `recipe/start-order.cfg`
- `recipe/permissions.cfg`
