/*****
* Created by Aakash Jain[17-12-25]
* Test Class: PolicyEvaluationService_Test
* Description: 
* Referenced From : 
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
*/

public class PolicyEvaluationService {
    
    public static void evaluatePolicies(Set<Id> policyIds) {
        
        if (policyIds == null || policyIds.isEmpty()) return;
        
        Date today = System.today();
        
        List<InsurancePolicy> policies = [SELECT Id,EffectiveDate,EffectiveFromDate,Expiry_Date__c,ExpirationDate,Active_Policy__c,(SELECT Id,IP_Effective_From_Date__c,IP_Effective_Date__c,EffectiveFromDate,mm_Effective_Date__c,mm_Posted_Date__c,Is_Cancelled__c FROM InsurancePolicyTransactions) FROM InsurancePolicy WHERE Id IN :policyIds ];
        
        List<InsurancePolicy> policiesToUpdate = new List<InsurancePolicy>();
        List<mm_Integration_Log__c> logs = new List<mm_Integration_Log__c>();
        
        system.debug('policies->'+policies);
        system.debug('policies->'+policies.size());
        
        for (InsurancePolicy policy : policies) {
            system.debug('policy->'+policy);
            
            Boolean hasCancelledTransaction = false;
            Boolean hasValidTransaction = false;
            
            Date policyEffectiveFrom = policy.EffectiveFromDate != null ? policy.EffectiveFromDate : Date.valueOf(policy.EffectiveDate);
            system.debug('policyEffectiveFrom->'+policyEffectiveFrom);
            system.debug('policyEffectiveFrom != null && today < policy.Expiry_Date__c->'+policyEffectiveFrom != null && today < policy.Expiry_Date__c);
            
            if (policyEffectiveFrom != null && today < policy.Expiry_Date__c) {
                
                for (InsurancePolicyTransaction txn : policy.InsurancePolicyTransactions) {
                    Date policyTransactionEffectiveFrom = txn.EffectiveFromDate != null ? txn.EffectiveFromDate : txn.mm_Effective_Date__c;
                    system.debug('txn->'+txn);
                    system.debug('policyTransactionEffectiveFrom->'+policyTransactionEffectiveFrom);
                    system.debug('txn.Is_Cancelled__c->'+txn.Is_Cancelled__c);
                    system.debug('txn.mm_Posted_Date__c->'+txn.mm_Posted_Date__c);
                    system.debug('policy.Expiry_Date__c->'+policy.Expiry_Date__c);
                    system.debug('policyEffectiveFrom->'+policyEffectiveFrom);
                    
                    if (txn.Is_Cancelled__c == true) {
                        hasCancelledTransaction = true;
                        break; // no need to check further
                    }
                    
                    // RULE – Valid transaction check
                    if (txn.mm_Posted_Date__c != null && policyTransactionEffectiveFrom != null && policyTransactionEffectiveFrom < policy.Expiry_Date__c && policyTransactionEffectiveFrom >= policyEffectiveFrom ) {
                        hasValidTransaction = true;
                    }
                }
            }
            
            Boolean shouldBeActive = (!hasCancelledTransaction && hasValidTransaction);
            
            if (policy.Active_Policy__c != shouldBeActive) {
                policiesToUpdate.add( new InsurancePolicy(
                    Id = policy.Id,
                    Active_Policy__c = shouldBeActive));
            }
        }
        
        if (!policiesToUpdate.isEmpty()) {
            Database.SaveResult[] results =
                Database.update(policiesToUpdate, false);
            
            for (Integer i = 0; i < results.size(); i++) {
                if (!results[i].isSuccess()) {
                    for (Database.Error err : results[i].getErrors()) {
                        logs.add(new mm_Integration_Log__c(
                            Insurance_Policy__c = policiesToUpdate[i].Id,
                            mm_Log_Time__c = System.now(),
                            mm_Failing_Component__c = 'PolicyEvaluationService',
                            Status_Code__c = String.valueOf(err.getStatusCode()),
                            mm_Message__c = err.getMessage()
                        ));
                    }
                }
            }
        }
        
        if (!logs.isEmpty()) {
            insert logs;
        }
    }
}