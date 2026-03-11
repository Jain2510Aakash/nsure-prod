/*****
* Created by Aakash Jain[05-11-2025]
* Test class: ActivePolicyOnDemandCalc_Test(100%)
* Referenced From : Quick action on account record page - Active Policy Evalutaion 
* Description : It will fetch all the related policy to an account(client).
* Author            Date            Description
* ==============================================================================================================================================================

*/
public class ActivePolicyOnDemandCalc {
    @InvocableMethod
    public static void activePolicyCriteria(List<String> accountIds) {
        if (accountIds == null) return;
        system.debug('accountIds->'+accountIds);
        List<InsurancePolicy> insurancePolictList = [SELECT Id,Active_Policy__c,Expiry_Date__c,(Select Id,mm_Posted_Date__c,Active_IPT__c,InsurancePolicyId,Is_Cancelled__c,InsurancePolicy.NameInsuredId FROM InsurancePolicyTransactions where mm_Posted_Date__c!= null) From InsurancePolicy where NameInsuredId =: accountIds[0]];
        system.debug('insurancePolictList->'+insurancePolictList);
        system.debug('insurancePolictList->'+insurancePolictList.size());
        evaluateActivePoliciesOnAccount(insurancePolictList);
    }
    
    public static void evaluateActivePoliciesOnAccount(List<InsurancePolicy> insurancePolictList){
        set<Id> insurancePolicyIdSet = new set<Id>();

        for (InsurancePolicy insurancePolicyRec : insurancePolictList){
            insurancePolicyIdSet.add(insurancePolicyRec.Id);
        }
        if(!insurancePolicyIdSet.isEmpty()){
            PolicyEvaluationService.evaluatePolicies(insurancePolicyIdSet);
        }
    }
}