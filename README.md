# Salesforce Engineering Patterns (Apex & LWC)

Sanitized, reusable Salesforce DX examples (API v62.0) showing the patterns I use in production orgs. There is no client data, no org IDs, and no proprietary business logic in this repository.

## Patterns included

1. **Bulkified Batch + Schedulable Processor**
   - `BatchRecordProcessor.cls` + `BatchRecordProcessorTest.cls`
   - Uses `Database.Batchable<SObject>`, `Database.Stateful`, and `Schedulable` with partial DML (`Database.update(scope, false)`) so one bad record never rolls back the rest of a chunk. Tracks processed, succeeded, and failed counts across batches.

2. **Named Credential External API Client + `HttpCalloutMock` Tests**
   - `ExternalApiClient.cls` + `ExternalApiClientTest.cls`
   - Routes all callouts through `callout:External_Service` with zero hardcoded credentials, explicit timeouts, typed request/response classes, and clean handling for `2xx`, `4xx`, and `5xx` responses. Tests cover success, validation errors, and server errors using `HttpCalloutMock`.

3. **Trigger Handler Base + Recursion Guard**
   - `RecursionGuard.cls`, `TriggerHandlerBase.cls`, and `TriggerHandlerBaseTest.cls`
   - Set-based record ID guard prevents infinite loops across self-updates while staying safe for bulk chunks. Includes a static bypass flag for controlled data migrations.

4. **Reusable Filterable Bulk-Action LWC Table**
   - `force-app/main/default/lwc/recordActionTable/`
   - Debounced search input, status picklist filter, multi-row selection, loading and empty states, toast notifications via `ShowToastEvent`, and imperative Apex callout wiring.

## Running in a scratch org or developer org

```bash
sf project deploy start --source-dir force-app
sf apex run test --tests BatchRecordProcessorTest,ExternalApiClientTest,TriggerHandlerBaseTest --result-format human
```

Note: `recordActionTable` uses a generic placeholder callback event (`bulkaction`) so it can be attached to any parent component or Apex controller without hardcoding custom objects.
