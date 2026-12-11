# CLAUDE.md

## Data source rule

Daylite.app is the system of record for contacts, companies, calendar items, and tasks.

- Use the Daylite MCP tools for any of that data.
- Do not use Contacts.app or Calendar.app. Do not read them through `osascript`, the Contacts or Calendar databases, or CardDAV or CalDAV caches.
- If Daylite MCP cannot provide something, tell the user and stop. Do not fall back to Apple apps.

## Daylite MCP scope

- Michael uses the Daylite MCP tools from this repo only. Do not rely on Daylite MCP from other directories.

## Session appearance

- Session color: orange. Claude cannot set this itself. At the start of a session, tell Michael to run `/color orange`.
- Prompt indicator: begin each reply with ☀️, the sun from the Daylite icon at https://www.daylite.app/. The image itself cannot appear in the prompt.
