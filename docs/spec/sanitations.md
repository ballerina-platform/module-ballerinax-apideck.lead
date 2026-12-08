_Author_:  @DimuthuMadushan \
_Created_: 2026/10/09 \
_Updated_: 2026/12/08 \
_Edition_: Swan Lake

# Sanitation for OpenAPI specification

This document records the sanitation done on top of the official OpenAPI specification from Apideck Lead. 
The OpenAPI specification is obtained from [wso2/api-specs](https://github.com/wso2/api-specs/blob/main/openapi/apideck/lead/10.63.0/openapi.yaml).
These changes are done in order to improve the overall usability, and as workarounds for some known language limitations.

1. Change the `url` property of the servers object
- **Original**: `https://unify.apideck.com`
- **Updated**: `https://unify.apideck.com/lead`
- **Reason**: Common prefix added to base URL to simplify endpoint paths.
<!-- auto-generated -->

2. Update the API Paths
- **Original**: Paths included common prefix `/lead` in each endpoint.
- **Updated**: Common prefix removed from endpoints as it is now in the base URL.
- **Reason**: Simplifies API paths and avoids duplication.
<!-- auto-generated -->

3. Change `MetaCursors next` to nullable
- **Original**: The `next` field in `MetaCursors` was `not nullable`.
- **Updated**: The `next` field has been updated to be `nullable`.
- **Reason**: The API can return a null value for this field.
<!-- auto-generated -->

4. Change `MetaCursors current` to nullable
- **Original**: The `current` field in `MetaCursors` was `not nullable`.
- **Updated**: The `current` field has been updated to be `nullable`.
- **Reason**: The API can return a null value for this field.
<!-- auto-generated -->

5. Change `MetaCursors previous` to nullable
- **Original**: The `previous` field in `MetaCursors` was `not nullable`.
- **Updated**: The `previous` field has been updated to be `nullable`.
- **Reason**: The API can return a null value for this field.
<!-- auto-generated -->

6. Change `MetaWarnings status_code` to nullable
- **Original**: The `status_code` field in `MetaWarnings` was `not nullable`.
- **Updated**: The `status_code` field has been updated to be `nullable`.
- **Reason**: The API can return a null value for this field.
<!-- auto-generated -->

7. Change `MetaWarnings error` to nullable
- **Original**: The `error` field in `MetaWarnings` was `not nullable`.
- **Updated**: The `error` field has been updated to be `nullable`.
- **Reason**: The API can return a null value for this field.
<!-- auto-generated -->

8. Change `MetaWarnings message` to nullable
- **Original**: The `message` field in `MetaWarnings` was `not nullable`.
- **Updated**: The `message` field has been updated to be `nullable`.
- **Reason**: The API can return a null value for this field.
<!-- auto-generated -->

9. Change `MetaWarnings operation` to nullable
- **Original**: The `operation` field in `MetaWarnings` was `not nullable`.
- **Updated**: The `operation` field has been updated to be `nullable`.
- **Reason**: The API can return a null value for this field.
<!-- auto-generated -->

10. **Simplified `info.description`**: The original description was a long Markdown developer guide covering headers, pagination, error types, API design and static IPs. It also held garbled characters, including raw C1 control characters (U+008F, U+009D) that YAML parsers reject. It was replaced with a one-sentence summary of the API, because this text becomes the generated client's documentation.

11. **Replaced the API-key security schemes with an explicit `Authorization` header parameter**: The spec declared three `apiKey` security schemes (`apiKey` as `Authorization`, `applicationId` as `x-apideck-app-id`, `consumerId` as `x-apideck-consumer-id`). The generator then built each request with `map<anydata> headerValues = {...headers}` and the API key added on top. That spread drops the `@http:Header` names, so the app-id and consumer-id headers went out as `xApideckAppId` and `xApideckConsumerId` and the API rejected them. The two ID headers were also already required header parameters on every operation. All three schemes, the top-level `security` and the per-operation `security: [apiKey]` entries were removed, and a required `Authorization` header parameter (`#/components/parameters/authorization`) was added to the five operations. The client now has no API-key configuration, and the caller passes `authorization`, `xApideckAppId` and `xApideckConsumerId` in each operation's headers record, which `http:getHeaderMap` sends under the right names. Applied to the original spec `docs/spec/openapi.yaml`.

12. **Made `name` optional in the `Lead` schema**: `Lead` required `name`, and it is the schema for the `createLead` request body, the `updateLead` request body and the `data` of `GetLeadResponse` and `GetLeadsResponse`. That forced callers to resend `name` on every PATCH update, and a response whose `fields` query parameter leaves `name` out failed data binding. The `required: [name]` list was removed, so the field is generated as `string name?`. The API still rejects a create without a name at runtime. Applied to the original spec `docs/spec/openapi.yaml` and to the aligned spec (`aligned_ballerina_openapi.yaml`, converted to `aligned_ballerina_openapi.json`), then the client was regenerated with `tooling/postfix.py`. If the spec is re-aligned, check that `Lead` no longer requires `name` in the aligned spec.

13. Restore the `apiKey` security scheme as a connector-level bearer credential, keep `x-apideck-app-id` as a per-operation header
- **Original**: Item 11 above removed the spec's three `apiKey`-type security schemes and turned `Authorization` into a required per-operation header parameter, because the generated client at the time built request headers by spreading a header record into a plain map, which dropped the `@http:Header` wire names for the hyphenated headers. `x-apideck-app-id` was already a required `components/parameters` entry (`applicationId`), `$ref`'d on all 5 real operations alongside `authorization`, so both had to be passed on every remote call.
- **Updated**: Added back a single security scheme, `apiKey` (`type: http`, `scheme: bearer`), referenced in a global `security: [{apiKey: []}]`. This gives `Authorization` to the client natively through `http:BearerTokenConfig` in `ConnectionConfig.auth` — the HTTP module's own auth handling sets the header, with no manual per-call header-map merge anywhere in `client.bal`. Removed only the `$ref: '#/components/parameters/authorization'` line from `leadsAll`, `leadsAdd`, `leadsOne`, `leadsUpdate` and `leadsDelete`; **re-added** `$ref: '#/components/parameters/applicationId'` to the same five operations, so `x-apideck-app-id` stays exactly where it was before item 11 touched it — a required per-operation header, generated into each `*Headers` record alongside `x-apideck-consumer-id` and `x-apideck-service-id`. The `components/parameters/authorization` definition is left in place, unreferenced. The three webhook callback operations (`leadCreated`, `leadUpdated`, `leadDeleted`) already override with `security: []` and keep no `x-apideck-*` parameters, so they are unaffected.
- **Reason**: An earlier version of this item tried a single merged `apiKey`+`applicationId` `ApiKeysConfig` (matching `module-ballerinax-apideck.proxy`'s design) so that both `Authorization` and `x-apideck-app-id` came from `init()`. That reproduced exactly the bug item 11 was routing around: whenever `bal openapi` has an `ApiKeysConfig` to merge into a call's headers, the generated code does `map<anydata> headerValues = {...headers}; headerValues["Authorization"] = ...; headerValues["x-apideck-app-id"] = ...; http:getHeaderMap(headerValues)` — the `{...headers}` spread into a `map<anydata>`-typed variable erases the `*Headers` record's static type, so `http:getHeaderMap` (which resolves `@http:Header` wire names via the argument's type) can no longer see the annotations on the *remaining* header-record fields and emits their bare Ballerina field names instead — so `x-apideck-consumer-id`/`x-apideck-service-id` went out wrong on every call. Confirmed directly: `bal test` against the mock failed 6/6 with `no header value found for 'x-apideck-consumer-id'`, and a minimal reproduction of the exact generated pattern in isolation showed the same literal-key-assignment fields (`Authorization`, `x-apideck-app-id`) coming out correctly while the headers-record field (`xApideckConsumerId`) came out unrenamed. `module-ballerinax-apideck.proxy` never hits this because its remote methods take a plain `map<string|string[]> headers` parameter (no `@http:Header`-annotated record) — there's no annotation to lose, so it isn't actually a reference for this code path. This design avoids the defect by removing the merge entirely: `Authorization` is set by `http:BearerTokenConfig` in `ConnectionConfig.auth` (idiomatic `http:Client` auth handling, no header-map spread), and `x-apideck-app-id` stays a header-record field exactly like the already-correct `x-apideck-consumer-id`/`x-apideck-service-id` — no remote method builds a merged header map anymore, so the type-erasure path is never exercised. This matches `module-ballerinax-apideck.accounting`'s original (pre-regeneration) design for the same two credentials.

14. **Hand-edited the generated mock stub and tests to fix `fields` projection and partial-update merge, instead of regenerating**: `tests/mock_service.bal`'s `GET /leads/{id}` handler ignored the `fields` query parameter and always returned the full `Lead`, and its `PATCH /leads/{id}` handler only merged the `name` and `title` fields from the payload, silently dropping any other field sent in an update (e.g. `status`). Fixed in place: `GET` now builds a `map<anydata>` projection from the stored lead, keeping only the top-level keys named in `fields` (dot-notation nested paths are reduced to their top-level segment); `PATCH` now merges every key present in the payload map (preserving explicit `null` clears) except `id`, instead of merging two hardcoded fields. Added `testGetLeadFieldsProjection` and `testUpdateLeadPreservesUnspecifiedFields` to `tests/test.bal`, and changed `testListLeads`'s non-empty assertion to only apply against the mock (`isLiveServer || response.data.length() > 0`), since a live account is not guaranteed to have existing leads.
- **Reason**: These are mock/test-support logic bugs, not something a spec sanitation can express or `postfix.py`'s mock-operations regeneration would fix — the mock stub's path/operation shape was already correct, only its per-operation handler bodies were incomplete. If `tests/mock_service.bal` is regenerated from the spec (stage 03 or a `postfix.py --mock-operations` run), the `fields` projection block in the `GET /leads/{id}` handler and the payload-merge loop in the `PATCH /leads/{id}` handler must be re-applied by hand, since regeneration will restore the bare pass-through/two-field logic.

## OpenAPI cli command

The following command was used to generate the Ballerina client from the OpenAPI specification. The command should be executed from the repository root directory.

```bash
bal openapi -i docs/spec/aligned_ballerina_openapi.json -o ballerina --mode client --client-methods remote --license docs/license.txt
```

Note: The license year is hardcoded to 2026, change if necessary.
