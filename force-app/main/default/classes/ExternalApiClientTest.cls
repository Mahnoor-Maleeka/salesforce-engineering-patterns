@IsTest
private class ExternalApiClientTest {
    private class StaticHttpMock implements HttpCalloutMock {
        private final Integer code;
        private final String body;

        StaticHttpMock(Integer code, String body) {
            this.code = code;
            this.body = body;
        }

        public HttpResponse respond(HttpRequest req) {
            Assert.areEqual('POST', req.getMethod(), 'Expected POST request.');
            HttpResponse res = new HttpResponse();
            res.setStatusCode(code);
            res.setHeader('Content-Type', 'application/json');
            res.setBody(body);
            return res;
        }
    }

    @IsTest
    static void handlesSuccessResponse() {
        Test.setMock(
            HttpCalloutMock.class,
            new StaticHttpMock(200, '{"referenceId":"REF-1042","message":"Accepted"}')
        );

        ExternalApiClient.SyncRequest payload = new ExternalApiClient.SyncRequest('EXT-1', 'Active', 150.00);
        Test.startTest();
        ExternalApiClient.SyncResponse res = ExternalApiClient.sendRecordUpdate(payload);
        Test.stopTest();

        Assert.isTrue(res.ok, '200 response should mark ok = true.');
        Assert.areEqual('REF-1042', res.referenceId);
    }

    @IsTest
    static void handlesClientValidationError() {
        Test.setMock(
            HttpCalloutMock.class,
            new StaticHttpMock(400, '{"error":"Invalid status"}')
        );

        ExternalApiClient.SyncRequest payload = new ExternalApiClient.SyncRequest('EXT-2', 'Bad', 0);
        Test.startTest();
        ExternalApiClient.SyncResponse res = ExternalApiClient.sendRecordUpdate(payload);
        Test.stopTest();

        Assert.isFalse(res.ok, '400 response should mark ok = false.');
        Assert.areEqual(400, res.statusCode);
    }

    @IsTest
    static void handlesServerError() {
        Test.setMock(HttpCalloutMock.class, new StaticHttpMock(500, ''));

        ExternalApiClient.SyncRequest payload = new ExternalApiClient.SyncRequest('EXT-3', 'Active', 75.50);
        Test.startTest();
        ExternalApiClient.SyncResponse res = ExternalApiClient.sendRecordUpdate(payload);
        Test.stopTest();

        Assert.isFalse(res.ok, '500 response should mark ok = false.');
        Assert.areEqual(500, res.statusCode);
    }
}
