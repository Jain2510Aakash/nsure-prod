/*****
* Created by Aakash Jain[01-12-2025]
* Test Class - UpdateAccountPolicyTimesQUE_Test(100%)
* Referenced From : FetchPolicyTransExtndQUE
* batch Size 1 
* Description : Update policy sync and activetime
* Author            Date            Description
* ==============================================================================================================================================================

*/public class UpdateAccountPolicyTimesQUE{
    @future
    public static void UpdateAccountFlag(String accountId) {
        if (String.isBlank(accountId)) return;
        
        Account acc = new Account(
            Id = accountId,
            Policy_Sync_Time__c = System.now(),
            Policy_Active_Time__c = System.now()
        );
        try {
            update acc;
        } catch (Exception e) {
            mm_Integration_Log__c log = new mm_Integration_Log__c(
                mm_Log_Time__c = System.now(),
                mm_Failing_Component__c = 'UpdateAccountPolicyTimesQUE',
                mm_Message__c = e.getMessage()
            );
            insert log;
        }
    }
}