@isTest
private class FetchPolicyTransExtndQUE_Test {

    // 🔹 MOCK CLASS FOR SUCCESS RESPONSE
    private class FetchPolicyTransExtndMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Provided sample JSON response
            String mockResponse = 
            '{"PolicyTransaction": {"Id": 9343091,"ClientLastPaidDate":"2026-06-30","PolicyTransaction":{"IsFullyPaid":true,"IsPaid":true}}}';

            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(mockResponse);
            res.setStatusCode(200);
            return res;
        }
    }

    // 🔹 MOCK CLASS FOR ERROR RESPONSE
    private class FetchPolicyTransExtndErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error":"Internal Server Error"}');
            return res;
        }
    }

    // 🔹 TEST SETUP DATA
    @testSetup
    static void setupData() {
        // Insight API config
        Insight_API_Details__c apiDetail = new Insight_API_Details__c(
            Name = 'InsightConfig',
            Insight_Endpoint__c = 'https://mock.insightapi.com',
            Insight_Username__c = 'testuser',
            Insight_Password__c = 'testpass',
            Request_Timeout__c = 60000
        );
        insert apiDetail;
        // Create Account (Client)
        Account acc = new Account(Name = 'Test Client', mm_INSIGHTS_Id__c = '1012391');
        insert acc;
        
        InsurancePolicy policy = new InsurancePolicy(
            Name = 'Test Policy',
            NameInsuredId = acc.Id,
            mm_External_Id__c = '1012391'
        );
        insert policy;
        // Policy Transaction record to be updated
        InsurancePolicyTransaction ipt = new InsurancePolicyTransaction(
            Name = 'Test Policy Transaction',
            InsurancePolicyId = policy.Id,
            mm_Insight_Record_ID__c = '9343091'
        );
        insert ipt;
    }

    // 🔹 MAIN TEST — SUCCESSFUL CALL
    @isTest
    static void testQueueable_SuccessfulUpdate() {
        // Get setup data
        InsurancePolicyTransaction ipt = [SELECT Id, mm_Insight_Record_ID__c FROM InsurancePolicyTransaction LIMIT 1];

        // Set mock callout
        Test.setMock(HttpCalloutMock.class, new FetchPolicyTransExtndMock());

        Test.startTest();
        FetchPolicyTransExtndQUE job = new FetchPolicyTransExtndQUE(9343091, ipt.Id);
        System.enqueueJob(job);
        Test.stopTest();
    }

    // 🔹 NEGATIVE TEST — 500 STATUS RESPONSE
    @isTest
    static void testQueueable_ErrorResponse() {
        // Get setup data
        InsurancePolicyTransaction ipt = [SELECT Id FROM InsurancePolicyTransaction LIMIT 1];

        // Set mock callout
        Test.setMock(HttpCalloutMock.class, new FetchPolicyTransExtndErrorMock());

        Test.startTest();
        FetchPolicyTransExtndQUE job = new FetchPolicyTransExtndQUE(999999, ipt.Id);
        System.enqueueJob(job);
        Test.stopTest();

    }
   
}