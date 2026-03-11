@IsTest
private class FetchPolicyTransByIdQUE_Test {

    /* =========================================================
       MOCK – SUCCESS RESPONSE
       ========================================================= */
    private class PolicyTransactionMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {

            String body =
            '{ "Results": [' +
            '{' +
            '"Id":3474387,' +
            '"PolicyId":1012391,' +
            '"accountId":"A-123",' +
            '"EffectiveDate":"2025-09-15",' +
            '"FromDate":"2025-09-01",' +
            '"InvoiceNumber":"INV001",' +
            '"ARCommission":500.00,' +
            '"IsPaid":true,' +
            '"PostedWhen":"2025-09-16T12:00:00Z",' +
            '"TransactionNumber":"TXN-001",' +
            '"TransactionTypeName":"Renewal"' +
            '}' +
            '] }';

            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody(body);
            return res;
        }
    }

    /* =========================================================
       MOCK – ERROR RESPONSE
       ========================================================= */
    private class ErrorMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error":"Internal Server Error"}');
            return res;
        }
    }

    /* =========================================================
       TEST SETUP
       ========================================================= */
    @TestSetup
    static void setupData() {

        Insight_API_Details__c api = new Insight_API_Details__c(
            Name = 'Insight Config',
            Insight_Endpoint__c = 'https://mock.api',
            Insight_Username__c = 'user',
            Insight_Password__c = 'pass',
            Request_Timeout__c = 60000
        );
        insert api;

        Account acc = new Account(
            Name = 'Test Client',
            mm_INSIGHTS_Id__c = '1012391'
        );
        insert acc;

        InsurancePolicy pol = new InsurancePolicy(
            Name = 'Test Policy',
            NameInsuredId = acc.Id,
            mm_External_Id__c = '1012391'
        );
        insert pol;
    }

    /* =========================================================
       POSITIVE TEST
       ========================================================= */
    @IsTest
    static void testSuccessPath() {

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new PolicyTransactionMock());

        System.enqueueJob(
            new FetchPolicyTransByIdQUE(1012391, 'a0P_test')
        );

        Test.stopTest();

    }

    /* =========================================================
       NEGATIVE TEST
       ========================================================= */
    @IsTest
    static void testErrorPath() {

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new ErrorMock());

        System.enqueueJob(
            new FetchPolicyTransByIdQUE(99999, 'a0P_error')
        );

        Test.stopTest();

    
    }
}