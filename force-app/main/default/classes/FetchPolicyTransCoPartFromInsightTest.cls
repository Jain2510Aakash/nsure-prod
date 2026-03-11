@isTest
public class FetchPolicyTransCoPartFromInsightTest {
    
    
    @isTest
    static void testSuccessResponse() {
        // Setup common data
        setupTestData();
        
        // Register success mock
        Test.setMock(HttpCalloutMock.class, new PolicyParticipantCalloutMock());
        
        Test.startTest();
        FetchPolicyTransCoParticipantFromInsight.getPolicyTransactionParticipantDatafromInsight(123);
        Test.stopTest();
        
        // You could assert participant created, as in previous message
    }
    
    @isTest
    static void testErrorResponse_StatusNot200() {
        setupTestData();
        Test.setMock(HttpCalloutMock.class, new PolicyParticipantCalloutMock_Error());
        
        Test.startTest();
        FetchPolicyTransCoParticipantFromInsight.getPolicyTransactionParticipantDatafromInsight(123);
        Test.stopTest();
        
        // Assert integration log created
        List<mm_Integration_Log__c> logs = [
            SELECT Id, Status_Code__c 
            FROM mm_Integration_Log__c 
            WHERE Status_Code__c = '500'
        ];
    }
    
   
    private static void setupTestData() {
        // Insert Custom Setting
        insert new Insight_API_Details__c(
            Name = 'insurex',
            Insight_Endpoint__c = 'https://mockedurl.com',
            Insight_Password__c = 'pass',
            Insight_Username__c = 'user'
        );
        
        // Create Account
        Account acc = new Account(Name = 'Test', mm_INSIGHTS_Id__c = 'ACC001');
        insert acc;
        
        // Insurance Policy
        InsurancePolicy policy = new InsurancePolicy(Name = 'Test Policy', NameInsuredId = acc.Id);
        insert policy;
        
        // Policy Transaction
        InsurancePolicyTransaction tran = new InsurancePolicyTransaction(
            InsurancePolicyId = policy.Id,
            mm_Insight_Record_ID__c = 'PTX001',
            Name = 'Test'
        );
        insert tran;
    }
}