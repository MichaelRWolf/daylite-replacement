---
name: daylite-opportunity-new
description: Create one Daylite opportunity from one pasted job description or recruiter email, with companyRoles, contactRoles, and a Job Description note. Invoked as /daylite-opportunity-new with the source text.
---

# Create a Daylite opportunity from a JD or email

## 0. Scope

- Runs only when invoked with `/daylite-opportunity-new` and one source (pasted text or one file path).
- Creates exactly one opportunity per invocation.
- Creates everything the source names: companies, agencies, and contacts. Capture as many org and contact links as the source supports.
- Near-match rule: if a name is close to an existing record but not exact, ask Michael which record to use before creating anything. Exact matches are used without asking.
- Creates with partial information. Does not wait for missing parts.
- Does not judge fit or filter roles. Michael decides that.
- No automation. No watching folders or mail.

## 1. Get the source text

- Pasted text after the invocation is the source.
- A file path (`.eml`, PDF, DOCX) is the source. Read it with the Read tool, or the matching document skill.

## 2. Title

Create the title without confirmation. Report it at the end.

- **Agency form:** `<Primary company> (<Agency>) - <Role>`
  - `Federal Reserve (Apex) - Scrum Master`
  - `NYL (Cprime) - Agile Coach`
  - `CAN Insurance (Cprime) - Technical Coach`
- **Direct form:** `<Company> - <Role>`
  - `Hunter - <Role>`
  - `Mondo - Collaborative Coach`
  - `Red Hat - Fishing`

Rules:

- Use the agency form when the recruiter's firm is not the company that owns the role.
- Use the direct form only when the company that owns the role is also the company sending the message.
- The parenthetical is always the agency.
- The text before the parenthetical is the primary company, the end client that owns the role.
- `<Role>` is the job title from the source, as written.

## 3. Companies

- Include every company the source names: the primary company, the agency, and any other organization in the text.
- For each company, call `find-companies` by name. If no match, call `create-company`.
- Never invent a company ID.

## 4. Contacts

- Include every person the source names as a recruiter, hiring manager, or contact, including the sender of the email.
- For each person, call `find-people` by name. If no match, call `create-person`.
- New person: attach a company role to the agency, or to the primary company if there is no agency. Use the email and phone from the source when they are given.
- Never invent a person ID.

## 5. Create the opportunity

Call `create-opportunity` once with:

- `name`: the title from step 2.
- `state`: `open`.
- `companyRoles`: one entry per company from step 3, each with `endpointID`. Leave `roleType` out.
- `contactRoles`: one entry per contact from step 4, each with `endpointID`.
- `details`: a short summary of what the source states about location, duration, submission rules, and recruiter.

Rules for `details` and roles:

- Use only what the source states. Do not infer tasks, dates, rates, or fit.
- Do not create notes, tasks, or placeholders for missing information.

Use Daylite's terms: companyRole and contactRole. Never say "company link" or "person link."

## 6. Job Description note

- Call `create-note` with title `Job Description` and the full source text as plain text.
- Call `link-daylite-records` with `sourceType: opportunity`, the new opportunity ID, `destinationType: note`, and the note ID.
- Run both calls in order, in the same step.

`link-daylite-records` handles only notes, tasks, and appointments. Companies and people attach through the roles in step 5.

## 7. Verify

Call `get-opportunity` with the new ID. Confirm the name, every companyRole, every contactRole, and the Job Description note are present. Report any mismatch.

## 8. Report

- Opportunity ID and final title. The opportunity is the newest record in the Daylite app, with all available info attached.
- Companies attached, marking which were created new.
- Contacts attached, marking which were created new.
- Note ID.
