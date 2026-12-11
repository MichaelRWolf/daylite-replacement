# Glossary

## Terms

- **DL**: Daylite, the CRM app (daylite.app). Used as a prefix in skill names such as `dl-kit-linkedin-message`.
- **LI**: LinkedIn.

## Preferred terms

Use the preferred term in SKILL.md text, prompts, and reports. The "Avoid" column lists terms that are wrong or ambiguous.

| Preferred        | Avoid               | Meaning                                                                                                                                                                                                       |
|------------------|---------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| record           | object              | A Daylite entity: person, note, project, task, opportunity. The Daylite MCP tools use "record".                                                                                                               |
| person record    | contact             | A Daylite person. "Contact" collides with Contacts.app, which the CLAUDE.md data source rule forbids.                                                                                                         |
| note record      | message, LI message | A Daylite note. "Message" means the text the user sent, not the record.                                                                                                                                       |
| message text     | message             | The text the user sent, stored verbatim as a note's `details`.                                                                                                                                                |
| KIT project      | KIT, Keep in touch  | Project record 10028, named exactly "KIT". Substring matches on "KIT" also hit "KIT 4X via LinkedIn - 2024-07" (77024), so never match on a substring. "Keep in touch" is project 449007, a different record. |
| link             | attach, add to, tag | Associate two records, for example a note record with a person record. Link tools only add links.                                                                                                             |
| unlink           | remove link         | Not available through the MCP. Only Michael can remove a link, in the Daylite GUI.                                                                                                                            |
| Daylite document | database, DB        | The open Daylite container of records that the MCP tools read and write.                                                                                                                                      |
