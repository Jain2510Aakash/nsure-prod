/*****
* Created by Aakash  [31-Oct-2025]
* Test Class: IPTTrigger_Test
* Description: Trigger helper for Insurance Policy transaction
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
* Aakash Jain		17-12-25		enqueued a job to recalc active policy for modified record
*/
public class IPTTriggerHelper {
    public static void afterInsertUpdate(List<InsurancePolicyTransaction> IPT_List){
        set<Id> insurancePolicyIds = new set<Id>();
        
        for(InsurancePolicyTransaction IPT : IPT_List){
            insurancePolicyIds.add(IPT.InsurancePolicyId);
        }
        if (!insurancePolicyIds.isEmpty()) {
            System.enqueueJob( new PolicyRecalcQueueable(insurancePolicyIds)
            ); 
            // database.executebatch(new BatchActivePolicy('Trigger',insurancePolicyIds,null,null)); 
        }
    }
    
    
    
    public static void beforeInsertUpdate(List<InsurancePolicyTransaction> IPT_List){
        List<InsurancePolicyTransaction> IPT_ListToUpdate = new  List<InsurancePolicyTransaction>();
        
        for(InsurancePolicyTransaction iptRec : IPT_List){
            
            Date policyEffectiveFrom = iptRec.IP_Effective_From_Date__c != null ? iptRec.IP_Effective_From_Date__c : iptRec.IP_Effective_Date__c;
            Date policyTransactionEffectiveFrom = iptRec.EffectiveFromDate != null ? iptRec.EffectiveFromDate : iptRec.mm_Effective_Date__c;
            
            Boolean isValid = (
                policyTransactionEffectiveFrom >= policyEffectiveFrom &&
                policyTransactionEffectiveFrom < iptRec.IP_Expiration_Date__c &&
                iptRec.IP_Expiration_Date__c > System.today() &&
                iptRec.Is_Cancelled__c == false &&
                iptRec.mm_Posted_Date__c != null
            );
            
            iptRec.Consider_for_Premium_Calc__c = isValid;       
        }
    }
}