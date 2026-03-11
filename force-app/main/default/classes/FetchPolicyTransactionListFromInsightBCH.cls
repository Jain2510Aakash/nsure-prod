/*****
* Created by Aakash Jain[28-10-2025]
* Test Class - fetchPolicyListFromInsight_Test
* Referenced From : fetchPolicyListFromInsight
* batch Size 1 
* Description : Query existing policy by external Id and make a HTTP call to get List of Policy Transaction by PolicyId
* Author            Date            Description
* ==============================================================================================================================================================
	
*/

global class FetchPolicyTransactionListFromInsightBCH implements Database.Batchable<SObject>  {
    global Set<String> policyExternalIdSet;
    global FetchPolicyTransactionListFromInsightBCH(Set<String> policyExternalIdSet) {
        this.policyExternalIdSet = policyExternalIdSet;
    }
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([Select Id,mm_External_Id__c from InsurancePolicy where mm_External_Id__c in : policyExternalIdSet]);
    }
    
    global void execute(Database.BatchableContext bc, List<InsurancePolicy> insurancePolicyList) {
        
        if(!insurancePolicyList.isEmpty()){
            for (InsurancePolicy policyRec : insurancePolicyList) {
                Integer policyInsightId = 0;
                try {
                    policyInsightId = Integer.valueOf(policyRec.mm_External_Id__c);
                    if(policyInsightId != 0)
                        System.enqueueJob(new FetchPolicyTransByIdQUE(policyInsightId,policyRec.Id));
                } catch (Exception e) {
                    System.debug('Error converting Id to Integer: ' + e.getMessage());
                    continue;
                }
            }
        }
    }
    
    global void finish(Database.BatchableContext bc) {}
}