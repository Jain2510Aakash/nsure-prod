@isTest
public class IPTTrigger_Test {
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
        
        
        // Trigger Manager Custom setting
        TriggerManager__c triggerManager = new TriggerManager__c(Name ='InsurancePolicyTransaction', Object__c = 'InsurancePolicyTransaction',Disable__c=false);
        insert triggerManager;

        // Create Account (Client)
        Account acc = new Account(Name = 'Test Client', mm_INSIGHTS_Id__c = '1012391');
        insert acc;
        
        InsurancePolicy policy = new InsurancePolicy(
            Name = 'Test Policy',
            NameInsuredId = acc.Id,
            mm_External_Id__c = '1012391',
            EffectiveDate = system.now(),
            EffectiveFromDate = system.Today(),
            ExpirationDate = system.now().addDays(10)
        );
        insert policy;
        // Policy Transaction record to be updated
        InsurancePolicyTransaction ipt = new InsurancePolicyTransaction(
            Name = 'Test Policy Transaction',
            InsurancePolicyId = policy.Id,
            mm_Insight_Record_ID__c = '9343099',
            mm_Effective_Date__c = system.today()
        );
        
        insert ipt;
    }
    @isTest
    static void test_IPTTrigger() {
        // Get setup data
        List<InsurancePolicyTransaction> ipt = [SELECT Id, mm_Insight_Record_ID__c,InsurancePolicyId FROM InsurancePolicyTransaction LIMIT 1];
        IPTTriggerHelper.afterInsertUpdate(ipt);
    }    
}