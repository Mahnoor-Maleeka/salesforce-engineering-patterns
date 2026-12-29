/**
 * Generic external REST API client using a Named Credential (zero hardcoded secrets).
 * Demonstrates typed request/response wrappers, explicit timeouts, and clear
 * handling for 2xx, 4xx, and 5xx HTTP responses.
 */
public with sharing class ExternalApiClient {
    private static final String NAMED_CREDENTIAL = 'callout:External_Service';
    private static final Integer DEFAULT_TIMEOUT_MS = 15000;

    public class ApiException extends Exception {}

    public class SyncRequest {
        public String externalId;
        public String status;
        public Decimal amount;

        public SyncRequest(String externalId, String status, Decimal amount) {
            this.externalId = externalId;
            this.status = status;
            this.amount = amount;
        }
    }

    public class SyncResponse {
        public Boolean ok;
        public Integer statusCode;
        public String referenceId;
        public String message;
    }

    public static SyncResponse sendRecordUpdate(SyncRequest payload) {
        if (payload == null || String.isBlank(payload.externalId)) {
            throw new ApiException('externalId is required before calling the external API.');
        }

        HttpRequest req = new HttpRequest();
        req.setEndpoint(NAMED_CREDENTIAL + '/v1/records/sync');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setTimeout(DEFAULT_TIMEOUT_MS);
        req.setBody(JSON.serialize(payload));

        HttpResponse res = new Http().send(req);
        return parseResponse(res);
    }

    @TestVisible
    private static SyncResponse parseResponse(HttpResponse res) {
        SyncResponse out = new SyncResponse();
        out.statusCode = res.getStatusCode();

        String rawBody = res.getBody();
        if (out.statusCode >= 200 && out.statusCode < 300) {
            out.ok = true;
            if (!String.isBlank(rawBody)) {
                Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(rawBody);
                out.referenceId = (String) parsed.get('referenceId');
                out.message = (String) parsed.get('message');
            }
            return out;
        }

        out.ok = false;
        out.message = String.isBlank(rawBody)
            ? 'HTTP ' + out.statusCode + ' error from external service.'
            : rawBody;
        return out;
    }
}
