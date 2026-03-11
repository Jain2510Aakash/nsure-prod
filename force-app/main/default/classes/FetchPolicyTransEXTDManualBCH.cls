/*****
* Created by Aakash Jain[28-10-2025]
* Test Class - FetchPolicyTransByIdQUE_Test
* Referenced From : FetchPolicyTransByIdQUE
* batch Size 1 
* Description : Fetch PolicyTransactions by External Id and Pass to FetchPolicyTransExtndQUE to get PolictTransaction Extended
* Author            Date            Description
* ==============================================================================================================================================================
	
*/

global class FetchPolicyTransEXTDManualBCH  implements Database.Batchable<SObject> {
    global Set<String> policyTransaExternalIdSet;
    global FetchPolicyTransEXTDManualBCH (Set<String> policyTransaExternalIdSet) {
        this.policyTransaExternalIdSet = policyTransaExternalIdSet;
    }
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([Select Id,mm_Insight_Record_ID__c from InsurancePolicyTransaction where mm_Insight_Record_ID__c in : policyTransaExternalIdSet]);
    }
    
    global void execute(Database.BatchableContext bc, List<InsurancePolicyTransaction> insurancePolicyTranList) {
        
        if(!insurancePolicyTranList.isEmpty()){
            for (InsurancePolicyTransaction policyTransRec : insurancePolicyTranList) {
                Integer policyTranInsightId = 0;
                try {
                    policyTranInsightId = Integer.valueOf(policyTransRec.mm_Insight_Record_ID__c);
                    if(policyTranInsightId != 0)
                        System.enqueueJob(new FetchPolicyTransExtndQUE(policyTranInsightId,policyTransRec.Id));
                } catch (Exception e) {
                    System.debug('Error converting Id to Integer: ' + e.getMessage());
                    continue;
                }
            }
        }
        
    }
    
    global void finish(Database.BatchableContext bc) {}
}