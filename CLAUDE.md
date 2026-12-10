# CLAUDE.md

## Data source rule

Daylite.app is the system of record for contacts, companies, calendar items, and tasks.

- Use the Daylite MCP tools for any of that data.
- Do not use Contacts.app or Calendar.app. Do not read them through `osascript`, the Contacts or Calendar databases, or CardDAV or CalDAV caches.
- If Daylite MCP cannot provide something, tell the user and stop. Do not fall back to Apple apps.
