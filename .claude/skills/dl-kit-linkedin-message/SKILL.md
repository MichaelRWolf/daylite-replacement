---
name: dl-kit-linkedin-message
description: Log a sent LinkedIn Keep-In-Touch (KIT) message in Daylite. Loops per person, prompts for name, opens their LinkedIn profile, prompts for the message text, and creates a "LI message to <First> <Last>" note record linked to the person record and the KIT project record. Use when the user says "KIT message", "log LI message", "keep in touch message", or invokes /dl-kit-linkedin-message.
---

# KIT LinkedIn message logging

## Scope

- Runs as a loop: one person per pass, until Michael says "done".
- Creates one note record per message, linked to the person record and to project record 10028 ("KIT").
- Does not edit the message text.
- Uses only the Daylite MCP tools.

### Prompt icons

- Person name prompt: `👤 Name of the person?`
- Message text prompt: `📝 Text of the message you sent?`

### Loop rules

- A pasted name starts the loop for that person.
- Pasted text that looks like a message uses the most recent person as the recipient.
- Anything else: follow the instruction.
- After each success, go straight to the name prompt. Do not ask for the message text again.
- Michael ends the loop by saying "done".

## Steps

### 1. Find the person

Call `find-people` with `searchText` set to the full name and `fields` set to `["firstName","lastName","urls","socialProfiles"]`. If there is more than one match, or none, ask Michael which one.

### 2. Open LinkedIn

- Use the LinkedIn entry in the person's `urls` if there is one, for example `https://www.linkedin.com/in/<handle>/`.
- If there isn't one, build a search URL `https://www.linkedin.com/search/results/people/?keywords=<First>%20<Last>`. Add it to the person's `urls` with label `LinkedIn` using `edit-person`, then open it.
- Open the URL in the external browser with `open "<url>"` in Bash.

### 3. Prompt for the message

Prompt `📝 Text of the message you sent?`

### 4. Create the note

Call `create-note` with:

- `title`: `LI message to <First> <Last>`
- `details`: the message text, verbatim. Do not edit or reformat it.

### 5. Link the note to the person

Call `edit-person` with `id` set to the person record ID and `noteIDsToAdd` set to `[noteId]`. This adds the note to the person record's notes. Both links are required.

### 6. Link the note to the KIT project

Call `edit-note` with `id` set to the note ID and `projectIDsToAdd` set to `[10028]`.

Before linking, confirm the project name is exactly `KIT`. Do not use a substring match. `find-projects` with `nameContains: "KIT"` also returns "KIT 4X via LinkedIn - 2024-07", so a substring search can pick the wrong project. If the ID is not 10028, stop and ask Michael.

### 7. Verify

Call `get-note` on the new record ID and check that `people` contains the person record and `projects` contains the KIT project record. Call `get-person` and check that the note is in the person record's `notes`.

### 8. Report

```text
## ✅ NOTE <id> created and linked

Links:
- 👤 <Name> (person <id>): note in person record, verified
- 📁 KIT (project 10028): verified
```

Then the next `👤 Name of the person?` prompt.

## Hard rules

- Note titles always use the form `LI message to <First> <Last>`. No date and no "(KIT)": the date shows in the view, and the project already implies KIT.
- Every note record gets two links: the person record (`noteIDsToAdd` on the person record) and project record 10028 ("KIT"). Never skip either one.
- Link only to project 10028, whose name is exactly "KIT". Never link to:
  - "KIT 4X via LinkedIn - 2024-07" (77024), which is closed
  - "Keep in touch" (449007)
- Daylite has no tools to unlink records or delete notes. If a link is wrong, say so and tell Michael to fix it in Daylite.
- Do not change the message text. Do not add links Michael did not ask for.
- If a Daylite call fails or returns something unexpected, show the output and stop. Do not retry a create.
