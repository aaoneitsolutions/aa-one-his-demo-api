# Rollback Boundaries

| Change | Default recovery approach | Required evidence |
|---|---|---|
| Application-only, backward-compatible | Redeploy prior verified artifact | Signature, compatibility check and smoke tests |
| Additive compatible migration | Prior app only if explicitly compatible; otherwise forward fix | Schema compatibility decision |
| Destructive or data-transforming migration | Tested forward fix or authorized restore | Isolated restore rehearsal and reconciliation plan |
| Corrupt or incomplete deployment | Stop writes, preserve evidence and follow incident/recovery runbooks | Incident record and approved decision |
| Suspected compromise | Do not simply roll back; contain, rotate credentials/keys and investigate | Security incident procedure |

No automatic database downgrade scripts are supplied. Forward-only migrations and verified restoration reduce the risk of silently losing clinical or financial data.
