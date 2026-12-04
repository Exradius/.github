# Security policy

## Reporting a vulnerability

Report it privately through GitHub: open the affected repository's **Security** tab and choose
**Report a vulnerability**. Do not open a public issue, pull request or discussion about it.

Say which repository and version or commit it affects, how to reproduce it, and what an
attacker gains. The conversation, the fix and the advisory stay in that private report until
a release fixes it.

## What counts

Exradius runs code an agent writes, with a project's secrets nearby. Anything that breaks one
of these promises is a vulnerability:

- A run pod cannot leave its isolation: no host access, no other pod's workspace, no
  Kubernetes API.
- A run reaches only the hosts its policy allows, through the egress proxy.
- A pod never holds the model key, a repository credential or an HTTP connection's secret
  header; the agent never reads the run token.
- A project reads only the secret stores the admin allowed for it, and no secret value appears
  in events, logs, transcripts or the panel.
- The admin API and the internal API accept only their own credentials.

A bug that needs cluster-admin rights or a compromised admin account to exploit is a bug, not
a vulnerability: report it as an issue.

## Supported versions

Until 1.0, fixes go into the latest release only.
