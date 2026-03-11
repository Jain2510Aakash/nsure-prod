@IsTest
public class PolicyRecalcQueueable_Test {

    @IsTest
    static void testQueueableExecution() {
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
            mm_External_Id__c = '1012391'
        );
        insert policy;
      
        Set<Id> policyIds = new Set<Id>{ policy.Id };

        Test.startTest();

        // Enqueue queueable
        System.enqueueJob(new PolicyRecalcQueueable(policyIds));

        Test.stopTest();

    }
}