---
name: dl-opportunity-new
description: Create one Daylite opportunity from one pasted job description or recruiter email, with companyRoles, contactRoles, and a Job Description note. Use when the user says "new opportunity" or "new JD", or invokes /dl-opportunity-new with the source text.
---

# Create a Daylite opportunity from a JD or email

## Scope

- Runs only when invoked with `/dl-opportunity-new` and one source (pasted text or one file path).
- Creates exactly one opportunity per invocation.
- Creates everything the source names: companies, agencies, and contacts. Captures as many org and contact links as the source supports.
- Near-match rule: if a name is close to an existing record but not exact, ask Michael which record to use before creating anything. Exact matches are used without asking.
- Creates with partial information. Does not wait for missing parts.
- Does not judge fit or filter roles. Michael decides that.
- No automation. No watching folders or mail.

## Steps

### 1. Get the source text

- Pasted text after the invocation is the source.
- A file path (`.eml`, PDF, DOCX) is the source. Read it with the Read tool, or the matching document skill.

### 2. Build the title

Create the title without confirmation. Michael edits it in Daylite if needed.

Format: `<Company> (<Agency>) - <Role>[ - <Where>]`

- WHO is the direct company, then a space, then the agency in parentheses. Either may be empty.
- WHAT is the role, as the source states it.
- `- <Where>` is optional. Add it only for a non-remote site. Omit it for remote roles.

Cases:

- Company and agency: `Federal Reserve (Apex) - Scrum Master - San Francisco`
- Company only: `Hunter - <Role>`
- Agency only: `(Apex) - <Role>`
- Remote, no agency: `Mondo - Collaborative Coach`

Rules:

- The company is the end client that owns the role. The agency is the firm that sent the message.
- If the sender's firm is the company that owns the role, leave the agency out.

### 3. Find or create companies

- Include every company the source names: the primary company, the agency, and any other organization in the text.
- For each company, call `find-companies` by name. If there is no match, call `create-company`.
- Never invent a company ID.

### 4. Find or create contacts

- Include every person the source names as a recruiter, hiring manager, or contact, including the sender of the email.
- For each person, call `find-people` by name. If there is no match, call `create-person`.
- New person: attach a company role to the agency, or to the primary company if there is no agency. Use the email and phone from the source when they are given.
- Never invent a person ID.

### 5. Create the opportunity

Call `create-opportunity` once with:

- `name`: the title from step 2.
- `state`: `open`.
- `companyRoles`: one entry per company from step 3, each with `endpointID`. Leave `roleType` out.
- `contactRoles`: one entry per contact from step 4, each with `endpointID`.
- `details`: a short summary of what the source states about location, duration, submission rules, and recruiter.

Use only what the source states. Do not infer tasks, dates, rates, or fit. Do not create notes, tasks, or placeholders for missing information.

### 6. Attach the Job Description note

- Call `create-note` with title `Job Description` and the full source text as plain text.
- Call `link-daylite-records` with `sourceType: opportunity`, the new opportunity ID, `destinationType: note`, and the note ID.
- Run both calls in order, in the same step.

### 7. Verify

Call `get-opportunity` with the new ID. Confirm the name, every companyRole, every contactRole, and the Job Description note are present. Report any mismatch.

## Hard rules

- Use Daylite's terms: companyRole and contactRole. Never say "company link" or "person link."
- `link-daylite-records` handles only notes, tasks, and appointments. Companies and people attach through the roles in step 5.
- Daylite has no unlink or delete. A wrong link is fixed by Michael in Daylite.
- Creates are not retry-safe. If a create's result is lost, read back with a find tool before trying again.
- If a call fails or returns something unexpected, show the output and stop.

## Report

```text
## ✅ OPPORTUNITY <id> created

Links:
- <final title> (opportunity <id>): verified
- 🏢 <Company> (company <id>): companyRole, <verified | created new>
- 🏢 <Agency> (company <id>): companyRole, <verified | created new>
- 👤 <Name> (person <id>): contactRole, <verified | created new>
- 📝 Job Description (note <id>): attached, verified
```

Then list anything Michael should check or edit in Daylite.
