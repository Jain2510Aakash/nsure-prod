@isTest
private class FetchPolicyTransPrtcpntSchTest {

    // ---------- MOCK 200 RESPONSE ----------
    private class DummyCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);

            // Correct JSON structure matching your wrapper
            res.setBody('{"Clients":[{"Id":"123","ClientName":"John Doe","ParentId":"123","ClientId":"1234"}]}');
            return res;
        }
    }

    // ---------- MOCK NON-200 RESPONSE ----------
    private class MockHttpResponseNon200 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(500);
            res.setBody('{"error":"Internal Server Error"}');
            return res;
        }
    }

    // ---------- INSERT TEST DATA ----------
    private static void setupTestData() {
        // Fix for getAll(): insert via custom object (not CMDT)
        Insight_API_Details__c api = new Insight_API_Details__c(
            Name = 'insurex',
            Insight_Endpoint__c = 'https://test.com',
            Insight_Username__c = 'testuser',
            Insight_Password__c = 'testpass',
            Request_Timeout__c = 3000
        );
        insert api;

        // Account with correct Insight Id (ClientId = 1234 from mock JSON)
        Account acc = new Account(
            Name = 'Test Acc',
            mm_INSIGHTS_Id__c = '1234',
            BillingStreet = '123 Testing',
            BillingCity = 'City',
            BillingState = 'State',
            BillingPostalCode = '0000',
            BillingCountry = 'AU'
        );
        insert acc;

        InsurancePolicy ip = new InsurancePolicy(
            Name = 'Test Policy',
            NameInsuredId = acc.Id
        );
        insert ip;

        // matching ParentId from mock JSON = "123"
        InsurancePolicyTransaction tran = new InsurancePolicyTransaction(
            Name = 'Test Tran',
            InsurancePolicyId = ip.Id,
            mm_Insight_Record_ID__c = '123'
        );
        insert tran;
    }

    // ---------- TEST SUCCESS SCENARIO ----------
    @isTest
    static void testSuccess() {
        setupTestData();
        Test.setMock(HttpCalloutMock.class, new DummyCalloutMock());

        Test.startTest();
        FetchPolicyTransCoParticipantFromInsight.getPolicyTransactionParticipantDatafromInsight(10);
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM InsurancePolicyParticipant]);
    }

    // ---------- TEST NON-200 ERROR SCENARIO ----------
    @isTest
    static void testErrorFlow() {
        setupTestData();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNon200());

        Test.startTest();
        FetchPolicyTransCoParticipantFromInsight.getPolicyTransactionParticipantDatafromInsight(10);
        Test.stopTest();

        System.assertEquals(1, 
            [SELECT COUNT() FROM mm_Integration_Log__c WHERE Status_Code__c = '500']);
    }
}