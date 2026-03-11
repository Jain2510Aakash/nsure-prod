@IsTest
public class ActivePolicyOnDemandCalc_Test {

    @TestSetup
    static void setupData() {

        // Required Insight API Config
        Insight_API_Details__c apiDetail = new Insight_API_Details__c(
            Name = 'InsightConfig',
            Insight_Endpoint__c = 'https://mock.insightapi.com',
            Insight_Username__c = 'testuser',
            Insight_Password__c = 'testpass',
            Request_Timeout__c = 60000
        );
        insert apiDetail;

        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create policies
        List<InsurancePolicy> policies = new List<InsurancePolicy>{
            new InsurancePolicy(Name = 'Policy Active', NameInsuredId = acc.Id, Active_Policy__c = false ),
            new InsurancePolicy(Name = 'Policy Cancelled', NameInsuredId = acc.Id, Active_Policy__c = true),
            new InsurancePolicy(Name = 'Policy No Transactions', NameInsuredId = acc.Id, Active_Policy__c = true),
            new InsurancePolicy(Name = 'Policy Expired', NameInsuredId = acc.Id, Active_Policy__c = true)
        };
        insert policies;

        // Active Transaction
        insert new InsurancePolicyTransaction(
            Name = 'Active Txn',
            InsurancePolicyId = policies[0].Id,
            Is_Cancelled__c = false,  
            mm_Posted_Date__c = Date.today()
        );

        // Cancelled Transaction
        insert new InsurancePolicyTransaction(
            Name = 'Cancelled Txn',
            InsurancePolicyId = policies[1].Id,
            Is_Cancelled__c = true,
            mm_Posted_Date__c = Date.today()
        );

        
    }

    @IsTest
    static void test_activePolicyCriteria() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        Test.startTest();
        ActivePolicyOnDemandCalc.activePolicyCriteria(new List<String>{ acc.Id });
        Test.stopTest();
    }

}