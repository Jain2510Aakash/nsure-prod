@isTest
public class FetchIPTListFromInsightBCH_Test {
    @testSetup
    static void setupTestData() {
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
        // Create test InsurancePolicy records
        List<InsurancePolicy> policyList = new List<InsurancePolicy>();
        
        policyList.add(new InsurancePolicy(
            Name = 'Test Policy 1',
            mm_External_Id__c = '12345',
            NameInsuredId = acc.Id
        ));
        insert policyList;
    }
    
    @isTest
    static void testBatchExecution() {
        // Prepare the set of External Ids
        Set<String> externalIdSet = new Set<String>{ '12345', '0' };
            
            // Create the batch instance
            Test.startTest();
        FetchPolicyTransactionListFromInsightBCH batchInstance = new FetchPolicyTransactionListFromInsightBCH(externalIdSet);
        
        // Execute batch with small scope (simulate size = 1)
        Database.executeBatch(batchInstance, 1);
        Test.stopTest();
        }
    
    @isTest
    static void testEmptyBatch() {
        // Empty set should not query or enqueue anything
        Set<String> emptySet = new Set<String>();
        
        Test.startTest();
        FetchPolicyTransactionListFromInsightBCH batchInstance = new FetchPolicyTransactionListFromInsightBCH(emptySet);
        Database.executeBatch(batchInstance, 1);
        Test.stopTest();
        
    }
}