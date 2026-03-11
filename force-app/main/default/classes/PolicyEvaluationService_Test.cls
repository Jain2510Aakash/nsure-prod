@IsTest
public class PolicyEvaluationService_Test {
    
    @TestSetup
    static void setupData() {
        
        Date today = System.today();
        Insight_API_Details__c apiDetails = new Insight_API_Details__c(
            Name = 'Default',
            Insight_Endpoint__c = 'https://mockendpoint.com',
            Insight_Username__c = 'testUser',
            Insight_Password__c = 'testPass',
            Request_Timeout__c = 120000
        );
        insert apiDetails;
        
        // Create Account (Client)
        Account acc = new Account(Name = 'Test Client', mm_INSIGHTS_Id__c = '101');
        insert acc;
        
        
        InsurancePolicy activePolicy = new InsurancePolicy(
            Name = 'Test Policy',
            NameInsuredId = acc.Id,
            mm_External_Id__c = '3474387',
            EffectiveDate = today.addDays(-30),
            EffectiveFromDate = today.addDays(-30),
            ExpirationDate = system.now().addDays(30),
            Active_Policy__c = false
        );
        insert activePolicy;
        
        insert new InsurancePolicyTransaction(
            name='test123123',
            InsurancePolicyId = activePolicy.Id,
            Is_Cancelled__c = false,
            mm_Posted_Date__c = today.addDays(-5),
            EffectiveFromDate = today.addDays(-10)
        );
        
        /* =========================
POLICY 2 – NO VALID TXN
Should remain INACTIVE
========================== */
        InsurancePolicy inactivePolicy = new InsurancePolicy(
            Name = 'Inactive Policy',
            NameInsuredId = acc.Id,
            mm_External_Id__c = '3474389',
            EffectiveDate = today.addDays(-30),
            EffectiveFromDate = today.addDays(-30),
            ExpirationDate = system.now().addDays(30),
            Active_Policy__c = false
        );
        insert inactivePolicy;
        
        insert new InsurancePolicyTransaction(
            name='test13123123',
            InsurancePolicyId = inactivePolicy.Id,
            Is_Cancelled__c = true, // Cancelled → invalid
            mm_Posted_Date__c = today.addDays(-5),
            EffectiveFromDate = today.addDays(-10)
        );
        
        /* =========================
POLICY 3 – EXPIRED
Should remain INACTIVE
========================== */
        InsurancePolicy expiredPolicy = new InsurancePolicy(
            Name = 'Expired Policy',
            NameInsuredId = acc.Id,
            mm_External_Id__c = '3474390',
            EffectiveDate = today.addDays(-90),
            EffectiveFromDate = today.addDays(-90),
            ExpirationDate = system.now().addDays(-1),
            Active_Policy__c = false
        );
        insert expiredPolicy;
        
        insert new InsurancePolicyTransaction(
            name='te342st123123',
            InsurancePolicyId = expiredPolicy.Id,
            Is_Cancelled__c = false,
            mm_Posted_Date__c = today.addDays(-10),
            EffectiveFromDate = today.addDays(-20)
        );
    }
    
    @IsTest
    static void testEvaluatePolicies_MainFlow() {
        
        Set<Id> policyIds = new Set<Id>();
        for (InsurancePolicy p : [
            SELECT Id FROM InsurancePolicy
        ]) {
            policyIds.add(p.Id);
        }
        
        Test.startTest();
        PolicyEvaluationService.evaluatePolicies(policyIds);
        Test.stopTest();
        
        
    }
    
    @IsTest
    static void testEvaluatePolicies_EmptyInput() {
        
        Test.startTest();
        PolicyEvaluationService.evaluatePolicies(new Set<Id>());
        PolicyEvaluationService.evaluatePolicies(null);
        Test.stopTest();
    }
}