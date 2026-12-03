# Use a Smart List through `_search`

Use this until MCP can run Smart Lists directly. See `feature_requst.md` in this directory for the feature request.

## Sources

- [Search overview](https://developer.daylite.app/reference/search-overview)
- [Filter syntax](https://developer.daylite.app/reference/search-filtering)
- [Contact search attributes](https://developer.daylite.app/reference/contact-search)
- [Authentication](https://developer.daylite.app/reference/authentication)
- [Contacts endpoints](https://developer.daylite.app/reference/contacts)

Base URL: `https://api.marketcircle.net/v1`. Search endpoint: `POST /v1/contacts/_search`. Query parameters: `limit` (default 50, max 250; 10 when `full-records=true`), `full-records`, `start`. Paging uses the `next` URL in the response.

## Steps

1. Write down each criterion in the Smart List, one per line, with its field, operator, and value. Include the top-level match mode (all or any) and each sub-group's match mode.
2. Map each field to its `_search` attribute. Check the contact-search page for the exact name. Examples from the docs: `email_addresses` (not `emails`), `phone_numbers` (digits only), `companies`, `tasks`, `birthday`, `anniversary`, `keywords`, `category`, `extra_fields`.
3. Map each operator. Use the operator names from the search-filtering page. Address fields take `blank` and `not_blank` as well as string operators.
4. Map the match modes. A Smart List's `match all` becomes multiple keys in one object (keys are AND). `match any` becomes an array of objects (array elements are OR). Check the exact shape against the contact-search page before building the body.
5. Write numbers as JSON numbers, not strings.
6. Do not search `self`. Match by `contact` or `contact_id` instead.
7. Do not search `colour` attributes. They are not searchable.
8. Run the search with `limit=250` and follow `next` until the response has no `next`. Count the records.
9. Compare the count with the Smart List's count in Daylite. Compare the record IDs too, if the count is small enough to check by hand. Do not treat the translation as correct until the two match.
10. Save the JSON body next to the Smart List's name, so the next run uses the same body.

## Quantifier pitfall

"All matching" over a related collection is true when the record has no related rows. A person with no addresses matches `all matching (street not blank, ZIP blank)`. Use `at least one matching` for "has an address that meets these criteria." Check the matching `_search` form (`any` vs `all`) against the contact-search page, and test it on a record with no addresses. Example: Olivia Balenger matched the "Needs Zip" Smart List with "all matching" but has no address records.

## Example: "Needs Zip"

Smart List (as built in Daylite):

- People that match all of the following
  - Addresses: at least one matching, match all of the following
    - Street: is not blank
    - ZIP/Postal Code: is blank

Candidate `_search` body (unverified; check against contact-search before use):

```json
{
  "addresses": {
    "any": {
      "street": { "not_blank": true },
      "postal_code": { "blank": true }
    }
  }
}
```

Run:

```bash
curl -s -X POST "https://api.marketcircle.net/v1/contacts/_search?limit=250&full-records=true" \
  -H "Authorization: Bearer $DAYLITE_TOKEN" \
  -H "Content-Type: application/json" \
  -d @needs-zip.json
```

Save the body as `needs-zip.json` and keep `$DAYLITE_TOKEN` out of the file. Do not commit the token.

## Open questions

- Exact JSON shape for `blank`, `not_blank`, `any`, and `all` on address fields.
- Whether `postal_code` `blank` also matches a value that is only whitespace. Check on a known record. The Daylite data has a postal code of `"22309 "` with a trailing space.
- Whether `full-records=true` includes the `addresses` array, so the result can be checked without a second request.
