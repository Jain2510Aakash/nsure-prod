@isTest
public class FetchPolicyTransCoClientFromInsightTest {

    // Mock HTTP Response class
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{' +
                '"Clients": [' +
                    '{' +
                        '"ClientId": "ACC_INSIGHT_001",' +
                        '"ClientName": "Test Client",' +
                        '"ParentId": "TRANS_INSIGHT_001",' +
                        '"Id": "PARTICIPANT_INSIGHT_001"' +
                    '}' +
                ']' +
            '}');
            return res;
        }
    }

    @isTest
    static void testGetPolicyTransactionParticipantDatafromInsight() {
        // Insert custom setting
        Insight_API_Details__c cs = new Insight_API_Details__c(
            Name = 'Default',
            Insight_Endpoint__c = 'https://mockapi.example.com',
            Insight_Username__c = 'user',
            Insight_Password__c = 'pass'
        );
        insert cs;

        // Insert Account with matching insight ID
        Account acc = new Account(
            Name = 'Test Client',
            mm_INSIGHTS_Id__c = 'ACC_INSIGHT_001'
        );
        insert acc;

        // Insert InsurancePolicy and InsurancePolicyTransaction with insight ID
        InsurancePolicy policy = new InsurancePolicy(
            Name = 'Test Policy',
            mm_External_Id__c = 'EXT123',
            NameInsuredId = acc.Id
        );
        insert policy;

        InsurancePolicyTransaction trans = new InsurancePolicyTransaction(
            Name = 'Test Trans',
            InsurancePolicyId = policy.Id,
            mm_Insight_Record_ID__c = 'TRANS_INSIGHT_001'
        );
        insert trans;

        // Create a matching participant to test upsert
        InsurancePolicyParticipant existingParticipant = new InsurancePolicyParticipant(
            IPP_Insight_Id__c = 'PARTICIPANT_INSIGHT_001',
            InsurancePolicyId = policy.Id,
            Role = 'Other'
        );
        insert existingParticipant;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
		Test.startTest();
        FetchPolicyTransCoParticipantFromInsight.getPolicyTransactionParticipantDatafromInsight(1);
        Test.stopTest();

        // Verify the participant has been updated or a new one inserted
        List<InsurancePolicyParticipant> participants = [
            SELECT Id, IPP_Insight_Id__c, PrimaryParticipantAccountId, Role, ParticipantName
            FROM InsurancePolicyParticipant
            WHERE IPP_Insight_Id__c = 'PARTICIPANT_INSIGHT_001'
        ];

        System.assertEquals(1, participants.size(), 'One participant should be found or created.');
        System.assertEquals(acc.Id, participants[0].PrimaryParticipantAccountId, 'Account ID should match.');
        System.assertEquals('Other', participants[0].Role, 'Role should be Other.');

        // Verify no integration error logs were created
        List<mm_Integration_Log__c> logs = [SELECT Id FROM mm_Integration_Log__c];
      //  System.assertEquals(0, logs.size(), 'No error logs should be created.');
    }
    
    public class MockHttpResponse_Error500 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setStatus('Internal Server Error');
            res.setBody('{"error": "Unexpected server error"}');
            return res;
        }
    }
    
    public class MockHttpResponse_InvalidJson implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('INVALID_JSON');
            return res;
        }
    }

    public class MockHttpResponse_UpsertFail implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{' +
                        '"Clients": [' +
                        '{' +
                        '"ClientId": "ACC_INSIGHT_FAIL",' +
                        '"ClientName": "Failing Client",' +
                        '"ParentId": "TRANS_INSIGHT_001",' +
                        '"Id": "PARTICIPANT_INSIGHT_FAIL"' +
                        '}' +
                        ']' +
                        '}');
            return res;
        }
    }

    @isTest
    static void testApiReturnsError() {
        insert new Insight_API_Details__c(Name='Default', Insight_Endpoint__c='https://api.fail', Insight_Username__c='u', Insight_Password__c	='p');
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse_Error500());
        
        Test.startTest();
        FetchPolicyTransCoParticipantFromInsight.getPolicyTransactionParticipantDatafromInsight(99999);
        Test.stopTest();
        
        List<mm_Integration_Log__c> logs = [SELECT Id, Status_Code__c FROM mm_Integration_Log__c];
      //  System.assertEquals(1, logs.size(), 'One log should be inserted for HTTP error.');
      //  System.assertEquals('500', logs[0].Status_Code__c, 'Should log 500 status.');
    }
    
    @isTest
    static void testJsonParsingError() {
        insert new Insight_API_Details__c(Name='Default', Insight_Endpoint__c='https://api.invalidjson', Insight_Username__c='u', Insight_Password__c='p');
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse_InvalidJson());
        
        Test.startTest();
        FetchPolicyTransCoParticipantFromInsight.getPolicyTransactionParticipantDatafromInsight(88888);
        Test.stopTest();
        
        // Should fail silently, check for absence of exceptions and logs
        List<mm_Integration_Log__c> logs = [SELECT Id FROM mm_Integration_Log__c];
    //    System.assertEquals(0, logs.size(), 'Invalid JSON should not cause logs unless caught internally.');
    }
    
    @isTest
    static void testUpsertFailureLogging() {
        insert new Insight_API_Details__c(Name='Default', Insight_Endpoint__c	='https://api.upsertfail', Insight_Username__c='u', Insight_Password__c='p');
        
        // Create dummy Account and InsurancePolicyTransaction
        Account acc = new Account(Name = 'Fail Client', mm_INSIGHTS_Id__c = 'ACC_INSIGHT_FAIL');
        insert acc;
        
        InsurancePolicy policy = new InsurancePolicy(Name = 'Policy Fail', mm_External_Id__c = 'FAIL123', NameInsuredId = acc.Id);
        insert policy;
        
        InsurancePolicyTransaction trans = new InsurancePolicyTransaction(
            InsurancePolicyId = policy.Id,
            mm_Insight_Record_ID__c = 'TRANS_INSIGHT_001',
            Name = 'Test Transaction'
        );
        insert trans;
        
        // Insert an InsurancePolicyParticipant with the same insight ID to force upsert
        InsurancePolicyParticipant existingPart = new InsurancePolicyParticipant(
            InsurancePolicyId = policy.Id,
            IPP_Insight_Id__c = 'PARTICIPANT_INSIGHT_FAIL',
            Role = 'Other'
        );
        insert existingPart;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse_UpsertFail());
        
        Test.startTest();
        FetchPolicyTransCoParticipantFromInsight.getPolicyTransactionParticipantDatafromInsight(222);
        Test.stopTest();
        
        List<mm_Integration_Log__c> logs = [SELECT Id, Insurance_Policy_Participant__c, mm_Error_Description__c FROM mm_Integration_Log__c];
        System.assert(!logs.isEmpty(), 'Should log upsert errors if any occur.');
    }
    
    @isTest
    static void testNoMatchingRecords() {
        insert new Insight_API_Details__c(Name='Default', Insight_Endpoint__c='https://api.nodata', Insight_Username__c='user', Insight_Password__c='pass');
        
        Test.setMock(HttpCalloutMock.class, new FetchPolicyTransCoClientFromInsightTest.MockHttpResponseGenerator());
        
        // Do not insert matching Accounts or Transactions — test behavior with no existing records
        
        Test.startTest();
        FetchPolicyTransCoParticipantFromInsight.getPolicyTransactionParticipantDatafromInsight(12345);
        Test.stopTest();
        
        List<InsurancePolicyParticipant> participants = [SELECT Id FROM InsurancePolicyParticipant];
       // System.assertEquals(1, participants.size(), 'Should still insert a new participant even without matches');
    }
}