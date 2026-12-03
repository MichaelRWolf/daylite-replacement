# Feature request: Allow MCP access to Smart Lists

## Summary

Smart Lists are a common way Daylite users work with their data. The MCP server and the API cannot see them. There is no tool or endpoint to list, read, or run a saved Smart List by ID or name. An integration has to copy each Smart List's criteria by hand into a `_search` body, and nothing confirms that the copy matches the Smart List.

## Why this matters

Professionals work from filters. They define criteria once in the tool, then work from the resulting list. That list stays dynamic: it updates as records change, and the criteria are the shared definition of who belongs on it. A Smart List is a saved, named definition. Its criteria are the part that matters, and they are the part the API cannot reach.

Today, a Smart List and an API search can return different results with no warning. The only check is to compare counts by hand in the Daylite UI.

## Use cases

This request gives two examples of Smart Lists that I need MCP to run. Each example shows a different way I want to use a Smart List from Claude Code.

### 1. "Needs Zip"

Smart List criteria:

- People that match all of the following:
  - Addresses: at least one matching, match all of the following
    - Street: is not blank
    - ZIP/Postal Code: is blank

Claude Code prompt:

```text
For every person in the "Needs Zip" Smart List that's newer than a year, call the /cleanup-address-because-daylite-did-not skill.
```

### 2. "KIT 4X/yr"

Used to track the keep-in-touch (KIT) cadence: people I want to contact four times a year.

Smart List "KIT 4X/yr": People that match all of the following. Keywords include all "KIT 4X/yr"; Category is Any; Do not match any of the following: Activity in last 90 days

Smart List criteria:

- People that match all of the following:
  - Keywords: include all "KIT 4X/yr"
  - Category: is Any
  - Do not match any of the following:
    - Activity: in last 90 days

The list as built is dynamic. It contains everyone tagged for the 4X/yr cadence who has no logged activity in the last 90 days, so a contact drops off when they are contacted and returns when the 90 days pass.

The same tag can also define a broader Smart List with only the tag condition, for example keywords contain "KIT 4X/yr" with no activity exclusion. Both variants need to work through the API, since the activity exclusion changes who is on the list and I may use either one.

#### Intended workflow: 2026 holiday letter with Claude Code

I run this from Claude Code, using the Daylite MCP server and this API. The workflow I want:

1. Claude Code reads the "KIT 4X/yr" Smart List, using either variant above.
2. For each person on the list, Claude Code sends an email with this text:

   > `<insert holiday letter here>`

3. Claude Code links each sent email to that person's Daylite record and to the project "2026-12 KIT 4X Holiday Letter".

Step 1 is the part this request is for. Without a way to read the Smart List, I have to translate its criteria by hand, and a wrong translation sends the letter to the wrong people. Steps 2 and 3 need the same list and also need a way to log an email in Daylite, linked to a person and a project. I have not confirmed that the API can log a sent email, so the request covers that too.

## Requested change

Allow MCP access to Smart Lists. An MCP client should be able to:

1. List the Smart Lists a user can see, with each one's name, owner, and record type.
2. Run a Smart List by ID and get its current results, with no copy of its criteria.

Exporting a Smart List's criteria as `_search`-compatible JSON is one way to get there, and it is a useful way to think about the problem. It is not the request itself. If Daylite can run the Smart List directly, the export step is unnecessary.

## Current workaround

1. Read the Smart List's criteria in the Daylite UI.
2. Translate each criterion by hand into the `_search` JSON.
3. Run the search and compare the count with the Smart List's count in Daylite.

Step 2 is manual, and step 3 is the only check. The API's address filters are documented, but there is no reference that maps each Smart List criterion to its `_search` form. The "KIT 4X/yr" list also needs a negated group (do not match any) and a relative date (in last 90 days), which makes the manual mapping harder to get right.

## Context

- Documented search: `POST /v1/contacts/_search`. [Search overview](https://developer.daylite.app/reference/search-overview)
- [Filter syntax](https://developer.daylite.app/reference/search-filtering)
- [Contact search attributes](https://developer.daylite.app/reference/contact-search)
- The developer API overview describes search as "designed to be similar to Daylite smart lists." Search and Smart Lists are close, so this is a gap in access, not a missing capability.
- The Daylite Local MCP Server's `find-people` tool has no address filter, so it cannot run the same criteria either.

## Acceptance criteria

- An MCP client can list Smart Lists and run one by ID, for both the "Needs Zip" Smart List and the "KIT 4X/yr" variants above.
- An email can be logged in Daylite through the API and linked to a person and to a project, so the holiday letter workflow can record each send.
- A query run through MCP returns the same records as the Smart List in Daylite, against the same data.
- If Daylite also offers `_search` JSON export, that export returns the same records too. Documentation then maps each criterion type to its `_search` attribute, including address fields (`street`, `postal_code`), keyword include-all, category, negated groups, and relative activity dates.

## Impact

- Keep-in-touch campaigns built on Smart Lists can run from the list as defined in Daylite, with no copy of the criteria to keep in sync.
- Reduces silent drift between a Smart List and the API search that replaces it.
