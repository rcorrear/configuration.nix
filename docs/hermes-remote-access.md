# Hermes remote access

The Hermes aspect enables the gateway API on port 8642 alongside Matrix.
Use the host's Tailscale address: the host trusts its Tailscale interface, and
this aspect does not open a public firewall port. Do not forward this port
from the internet; the listener uses HTTP, so use Tailscale or an SSH tunnel.

## Create the server key

Generate a random bearer token locally (do not paste it into Git or chat):

```sh
openssl rand -hex 32
```

Save the result in the **Infrastructure** 1Password vault as an item named
**hermes-agent**, in a password field named **api-server-key**. Ensure the
existing secretspec service account can read that item. This is a new,
self-generated server credential, not your OpenRouter API key.

Create the item before deploying: secretspec now requires it for Hermes.
The existing runtime secret export supplies it as `API_SERVER_KEY`; no
secret value belongs in the Nix configuration or Nix store.

## Deploy and connect

Rebuild OK1EBF using the repository's normal deployment workflow:

```sh
sudo nixos-rebuild switch --flake .#OK1EBF
```

From another machine on the same tailnet, configure Hermes One:

- Connection mode: **Remote**
- Remote URL: `http://ok1ebf:8642` (or the host's Tailscale IP)
- Server API key: the generated token
- Chat transport: **Legacy**, if the app offers a transport selector

This is the gateway's legacy OpenAI-compatible API, not the dashboard.
Dashboard-only management features are not enabled by this configuration.
Tailscale ACLs must allow your client to reach OK1EBF on TCP 8642.

Check reachability without sending a credential:

```sh
curl --fail http://ok1ebf:8642/health
```

Then test authentication from a shell with `API_SERVER_KEY` securely supplied
in its environment:

```sh
curl --fail http://ok1ebf:8642/v1/models \
  -H "Authorization: Bearer $API_SERVER_KEY"
```

If startup fails, inspect `journalctl -u secretspec-secrets -u hermes-agent`.
To rotate the key, replace the 1Password field and refresh secretspec's runtime
export using the normal secret-refresh workflow, then restart `hermes-agent`
and update Hermes One with the same new value.
