@isTest
public class BatchActivePolicyV1_Test {
    @testSetup()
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
        // Create sample Insurance Policies
        List<InsurancePolicy> policyList = new List<InsurancePolicy>();
        for (Integer i = 0; i < 1; i++) {
            policyList.add(new InsurancePolicy(
                Name = 'Test Policy ' + i,
                EffectiveDate = System.today().addDays(-30),
                ExpirationDate = System.today().addDays(30),
                NameInsuredId = acc.Id,
                Active_Policy__c = true
            ));
        }
        
        policyList.add(new InsurancePolicy(
            Name = 'Invalid Policy',
            EffectiveDate = System.today().addDays(-30),
            ExpirationDate = null, // causes validation failure
            NameInsuredId = acc.Id,
            Active_Policy__c = false
        ));
        
        
        insert policyList;
        
        // Create Policy Transactions — Active and Cancelled scenarios
        List<InsurancePolicyTransaction> iptList = new List<InsurancePolicyTransaction>();
        
        // 1️⃣ Policy 0 → All Active Transactions → Policy should remain ACTIVE
        iptList.add(new InsurancePolicyTransaction(
            Name = 'Active Txn 1',
            InsurancePolicyId = policyList[0].Id,
            Is_Cancelled__c = false,
            mm_Posted_Date__c = System.today().addDays(-2)
        ));
        iptList.add(new InsurancePolicyTransaction(
            Name = 'Active Txn 2',
            InsurancePolicyId = policyList[0].Id,
            Is_Cancelled__c = false,
            mm_Posted_Date__c = System.today().addDays(-1)
        ));
        
        // 2️⃣ Policy 1 → One Cancelled Transaction → Policy should become INACTIVE
        iptList.add(new InsurancePolicyTransaction(
            Name = 'Cancelled Txn',
            InsurancePolicyId = policyList[0].Id,
            Is_Cancelled__c = true,
            mm_Posted_Date__c = System.today().addDays(-5)
        ));
        
        // 3️⃣ Policy 2 → No valid active transactions (Posted Date = null) → Policy should be INACTIVE
        iptList.add(new InsurancePolicyTransaction(
            Name = 'Invalid Txn',
            InsurancePolicyId = policyList[0].Id,
            Is_Cancelled__c = false,
            mm_Posted_Date__c = null
        ));
        
        insert iptList;
    }
    @isTest
    static void testBatchActivePolicy_Logic() {
        // Fetch policies
        List<InsurancePolicy> policies = [SELECT Id FROM InsurancePolicy];
        
        // Pass all policy IDs to the batch class
        Set<Id> policyIds = new Set<Id>();
        for (InsurancePolicy ip : policies) {
            policyIds.add(ip.Id);
        }
        
        // Run the batch in "Testing" mode
        Test.startTest();
        BatchActivePolicyV1 batchObj = new BatchActivePolicyV1();
        Database.executeBatch(batchObj, 10);
        Test.stopTest();
        
    }
    @isTest
    static void testBatchActivePolicy_onehourLogic() {
        // Fetch policies
        List<InsurancePolicy> policies = [SELECT Id FROM InsurancePolicy];
        
        // Pass all policy IDs to the batch class
        Set<Id> policyIds = new Set<Id>();
        for (InsurancePolicy ip : policies) {
            policyIds.add(ip.Id);
        }
        
        // Run the batch in "Testing" mode
        Test.startTest();
        BatchActivePolicy_dynamicMin batchObj = new BatchActivePolicy_dynamicMin(180);
        Database.executeBatch(batchObj, 200);
        Test.stopTest();
        
    }
}