/*****
* Created by Aakash  [18-Nov-2025]
* Test Class: BatchPremiumFieldsCalc_Test
* Description: Update fields in Premium section
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
//            [Select Id,Consider_for_Premium_Calc__c,Is_Cancelled__c,mm_Premium_Amount__c,mm_Broker_Fee__c,mm_Comm__c,mm_Gross_Written_Premium__c,Total_AR_Income_ex_GST__c,IP_Expiration_Date__c,IP_Effective_Date__c,mm_Effective_Date__c,mm_Posted_Date__c,IP_Effective_From_Date__c from InsurancePolicyTransaction order by InsurancePolicyId asc])

*/

global class BatchPremiumFieldsCalc implements Database.Batchable<SObject> {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        
        return Database.getQueryLocator([SELECT Id,IP_Effective_From_Date__c,IP_Effective_Date__c,EffectiveFromDate,mm_Effective_Date__c,IP_Expiration_Date__c,Is_Cancelled__c,mm_Posted_Date__c,Consider_for_Premium_Calc__c FROM InsurancePolicyTransaction WHERE IP_Expiration_Date__c != NULL  ]);
    }
    
    global void execute(Database.BatchableContext bc, List<InsurancePolicyTransaction> scope) {
        
        List<InsurancePolicyTransaction> recordsToUpdate =  new List<InsurancePolicyTransaction>();
        for (InsurancePolicyTransaction iptRec : scope) {
            
            Date policyEffectiveFrom = iptRec.IP_Effective_From_Date__c != null ? iptRec.IP_Effective_From_Date__c : iptRec.IP_Effective_Date__c;
            
            Date policyTransactionEffectiveFrom = iptRec.EffectiveFromDate != null ? iptRec.EffectiveFromDate : iptRec.mm_Effective_Date__c;
            
            Boolean isValid = policyTransactionEffectiveFrom != null &&
                policyEffectiveFrom != null &&
                iptRec.IP_Expiration_Date__c != null &&
                policyTransactionEffectiveFrom >= policyEffectiveFrom &&
                policyTransactionEffectiveFrom < iptRec.IP_Expiration_Date__c &&
                iptRec.IP_Expiration_Date__c > System.today() &&
                iptRec.Is_Cancelled__c == false &&
                iptRec.mm_Posted_Date__c != null;
            
            if (iptRec.Consider_for_Premium_Calc__c != isValid) {
                iptRec.Consider_for_Premium_Calc__c = isValid;
                recordsToUpdate.add(iptRec);
            }
        }
        
        if (!recordsToUpdate.isEmpty()) {
            update recordsToUpdate;
        }
    }
    
    
    global void finish(Database.BatchableContext bc) {
    }
}