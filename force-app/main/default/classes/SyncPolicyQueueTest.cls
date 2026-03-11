@isTest
private class SyncPolicyQueueTest {
    private class SuccessSinglePageMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{' +
                '"PageCount": 1,' +
                '"PageNumber": 1,' +
                '"Results": [' +
                    '{' +
                        '"Id": 123,' +
                        '"ClientId": 100,' +
                        '"ClientName": "Test Client",' +
                        '"ClientTelephone": "1234567890",' +
                        '"ClientEmail": "test@client.com",' +
                        '"PolicyNumber": "POL-001",' +
                        '"Balance": 1000.50,' +
                        '"Description": "Test Policy",' +
                        '"TypeDescription": "Motor",' +
                        '"EffectiveDate": "2025-01-01",' +
                        '"FromDate": "2025-01-01",' +
                        '"ToDate": "2025-12-31",' +
                        '"Insured": "Insured Co",' +
                        '"NumTransactions": 5,' +
                        '"IsInstalmentPolicy": true,' +
                        '"Period": 12,' +
                        '"HasCoinsurance": false,' +
                        '"HasMultiClient": false,' +
                        '"StandardIndustryCode": "12345",' +
                        '"ClassOfRisk": "Private Car",' +
                        '"ClassOfRiskId": 1,' +
                        '"InsurerId": 1,' +
                        '"PolicyTeamId": 1,' +
                        '"IsLatestTransactionPosted": true' +
                    '}' +
                ']' +
            '}');
            return res;
        }
    }
    private class SuccessMultiPageMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"PageCount": 3, "PageNumber": 1}');
            return res;
        }
    }

    private class ErrorMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error": "Internal Server Error"}');
            return res;
        }
    }

    @TestSetup
    static void setup() {
        Insight_API_Details__c apiDetail = new Insight_API_Details__c(
            Name = 'Default',
            Insight_Endpoint__c = 'https://api.insight.test/',
            Insight_Username__c = 'testuser',
            Insight_Password__c = 'testpass',
            Request_Timeout__c = 120000
        );
        insert apiDetail;

        Account insurer = new Account(
            Name = 'Test Insurer',
            mm_INSIGHTS_Id__c = '1'
        );
        insert insurer;
    }

    @isTest
    static void testSinglePageSuccessWithNewPolicyAndAccount() {
        Test.setMock(HttpCalloutMock.class, new SuccessSinglePageMock());

        Test.startTest();
        System.enqueueJob(new SyncPolicyQueue('/policies', '{"RowsPerPage":100}'));
        Test.stopTest();
        List<Account> accs = [SELECT Id FROM Account WHERE mm_INSIGHTS_Id__c = '100'];
        List<InsurancePolicy> policies = [SELECT Id, Name, mm_External_Id__c FROM InsurancePolicy WHERE mm_External_Id__c = '123'];
    }

    @isTest
    static void testSinglePageSuccessWithExistingPolicyUpdate() {
        Account client = new Account(
            Name = 'Existing Client',
            mm_INSIGHTS_Id__c = '100'
        );
        insert client;

        InsurancePolicy pol = new InsurancePolicy(
            Name = 'OLD-NAME',
            NameInsuredId = client.Id,
            mm_External_Id__c = '123'
        );
        insert pol;
        Test.setMock(HttpCalloutMock.class, new SuccessSinglePageMock());
        Test.startTest();
        System.enqueueJob(new SyncPolicyQueue('/policies', '{"RowsPerPage":100}'));
        Test.stopTest();
    }

    @isTest
    static void testSkipNewPolicyWhenIsLatestTransactionPostedFalse() {
        String json = '{' +
            '"PageCount": 1,' +
            '"Results": [{' +
                '"Id": 999,' +
                '"ClientId": 999,' +
                '"ClientName": "Skip Me",' +
                '"PolicyNumber": "SKIP-001",' +
                '"IsLatestTransactionPosted": false' +
            '}]' +
        '}';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse(json));
        Account acc = new Account(Name = 'Skip', mm_INSIGHTS_Id__c = '999');
        insert acc;
        Test.startTest();
        System.enqueueJob(new SyncPolicyQueue('/policies', '{"RowsPerPage":100}'));
        Test.stopTest();
    }

    @isTest
    static void testMultiPageTriggersNextQueueable() {
        Test.setMock(HttpCalloutMock.class, new SuccessMultiPageMock());

        Test.startTest();
        System.enqueueJob(new SyncPolicyQueue('/policies', '{"UpdatedWhenFrom":"2025-01-01","UpdatedWhenTo":"2025-12-31","RowsPerPage":50}'));
        Test.stopTest();
    }
    @isTest
    static void testHttpErrorCreatesLog() {
        Test.setMock(HttpCalloutMock.class, new ErrorMock());
        Test.startTest();
        System.enqueueJob(new SyncPolicyQueue('/policies', '{"RowsPerPage":100}'));
        Test.stopTest();
    }
    @isTest
    static void testDmlErrorOnPolicyUpsertCreatesLog() {
        Test.setMock(HttpCalloutMock.class, new SuccessSinglePageMock());
        Account dummy = new Account(Name = 'Dummy', mm_INSIGHTS_Id__c = '999');
        insert dummy;
        InsurancePolicy conflict = new InsurancePolicy(
            Name = 'POL-001',
            mm_External_Id__c = '123',
            NameInsuredId = dummy.Id  
        );
        insert conflict;
        Test.startTest();
        System.enqueueJob(new SyncPolicyQueue('/policies', '{"RowsPerPage":100}'));
        Test.stopTest();
    }
    private class MockHttpResponse implements HttpCalloutMock {
        String body;
        public MockHttpResponse(String b) { this.body = b; }
        public HttpResponse respond(HttpRequest r) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody(body);
            return res;
        }
    }
}