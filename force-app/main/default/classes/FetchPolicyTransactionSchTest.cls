@isTest
public class FetchPolicyTransactionSchTest {
    
    @isTest
    public static void testBatchExecution(){
        Insight_API_Details__c setting = new Insight_API_Details__c();
        setting.Insight_Endpoint__c= 'https://nsureptyltd--partial.sandbox.my.salesforce.com/';
        setting.Insight_Password__c= 'Whatever';
        setting.Insight_Username__c= 'Whatever';
        setting.name = 'insurex';
        insert setting;
        
        
        // Create a new Account record
        
        Account testAccount = new Account(
            Name = 'Test Account',
            BillingStreet = '123 Main St',
            BillingCity = 'Test City',
            BillingState = 'CA',
            BillingPostalCode = '12345',
            BillingCountry = 'US',
            Phone = '555-555-5555',
            mm_INSIGHTS_Id__c= '1234'
        );
        insert testAccount;
        
        InsurancePolicy Ip = new InsurancePolicy();
        Ip.Name = 'Testing Policy';
        Ip.NameInsuredId = testAccount.Id;
        insert Ip;
        
        Test.startTest();
        SchedulableContext sc = null;
        FetchPolicyTransactionScheduler tsc = new FetchPolicyTransactionScheduler();
        tsc.execute(sc);
        
        
        //BatchFetchPolicyTransactionParticipants batch = new BatchFetchPolicyTransactionParticipants();
        //Database.executeBatch(batch, 10);
        
        Test.stopTest();
    }
 
}