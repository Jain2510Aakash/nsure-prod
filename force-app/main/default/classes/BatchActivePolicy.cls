/*****
* Created by Aakash Jain  [3-11-2025]
* Test Class: BatchActivePolicy_Test
* Description: Mark Policies as Active
* Change log
*
*1. Today date sould be less then expiration date on policy
*2. Effective date on IPT should be less then expiration date on IP
*3. Effective Date on IPT should be greater then or equal to Effective Date on IP
*4. IPT should have Posted Date(Should not be null)
*   query = 'SELECT InsurancePolicyId FROM InsurancePolicyTransaction WHERE mm_Posted_Date__c != null AND Active_IPT__c = true AND IP_Effective_Date__c != null GROUP BY InsurancePolicyId LIMIT 10 ';
limit 50,000,000 order by createddate desc
[SELECT InsurancePolicyId,mm_Posted_Date__c,Active_IPT__c FROM InsurancePolicyTransaction WHERE mm_Posted_Date__c != null AND Active_IPT__c = true LIMIT 1 ]



SELECT Id, Name, CreatedDate,Active_IPT__c,Is_Cancelled__c,mm_Posted_Date__c,IP_Effective_Date__c,IP_Expiration_Date__c,InsurancePolicy.Active_Policy__c,InsurancePolicy.EffectiveDate,InsurancePolicy.ExpirationDate
FROM InsurancePolicyTransaction
WHERE InsurancePolicy.NameInsured.Id = '001Og00000Ly7xRIAR'

* *****************************************************************DAILY****************************************************************************************
* Author            Date            Description
* ==============================================================================================================================================================
*/ 

global class BatchActivePolicy implements Database.Batchable<SObject> {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        
        return Database.getQueryLocator([SELECT Id FROM InsurancePolicy WHERE ExpirationDate != NULL]);
    }
    
    
    global void execute(Database.BatchableContext bc, List<InsurancePolicy> scope) {
        
        Set<Id> policyIds = new Set<Id>();
        for (InsurancePolicy p : scope) {
            policyIds.add(p.Id);
        }
        
        PolicyEvaluationService.evaluatePolicies(policyIds);
    }
    
    global void finish(Database.BatchableContext bc) {}

}