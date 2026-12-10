# Feature request: Daylite MCP, link a company to an existing project

## Summary

A project can take a company role only at creation. The MCP server cannot add one later, so a forgotten company must be fixed by hand in Daylite.

## Working example (1 prompt)

```text
Create a project named "Resolve Cheboygan problems" and link it to company AT&T Wireless.
```

Result: the project is created with the AT&T Wireless company role.

## Broken example (2 prompts)

Prompt 1:

```text
Create a project named "Resolve Cheboygan problems".
```

Prompt 2:

```text
Link this project to company AT&T Wireless.
```

Result:

```text
project and company cannot be linked or unlinked. [code=invalid_parameter parameter=sourceType]
```

Workaround: add the company role by hand in Daylite.

## Request

Let `edit-project` or the link tool add company roles to existing projects.

## Found with

Claude (claude-haiku-5-5), the model active on 2026-12-08, using the Daylite MCP server version 2026.48.0 (Daylite app version 2026.48.0, build 22447).
