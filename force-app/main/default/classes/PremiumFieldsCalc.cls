/*****
* Created by Aakash  [18-Nov-2025]
* Test Class: BatchPremiumFieldsCalc_Test
* Description: Update fields in Premium section on Demand
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
* Aakash Jain 		17-12-25		used effective from date instead of effective date from policy and ipt and as a fallback use effective date
*/
public class PremiumFieldsCalc {
    @InvocableMethod
    public static void premiumFieldsCalcCriteria(List<String> policyId) {
        if (policyId == null) return;
        system.debug('policyId->'+policyId); 
        List<InsurancePolicyTransaction> IPT_List = [Select Id,Consider_for_Premium_Calc__c,Is_Cancelled__c,mm_Premium_Amount__c,mm_Broker_Fee__c,mm_Comm__c,mm_Gross_Written_Premium__c,Total_AR_Income_ex_GST__c,IP_Expiration_Date__c,IP_Effective_Date__c,mm_Effective_Date__c,mm_Posted_Date__c,IP_Effective_From_Date__c,EffectiveFromDate from InsurancePolicyTransaction where InsurancePolicyId =: policyId[0]];
        List<InsurancePolicyTransaction> IPT_ListToUpdate = new  List<InsurancePolicyTransaction>();
        List<mm_Integration_Log__c> errorLogs = new List<mm_Integration_Log__c>();
        
        if(!IPT_List.isEmpty()){
            for(InsurancePolicyTransaction iptRec : IPT_List){
                InsurancePolicyTransaction iptRecUpdate = new InsurancePolicyTransaction();
                iptRecUpdate.Id = iptRec.Id;
                 
                Date policyEffectiveFrom = iptRec.IP_Effective_From_Date__c != null ? iptRec.IP_Effective_From_Date__c : iptRec.IP_Effective_Date__c;
                Date policyTransactionEffectiveFrom = iptRec.EffectiveFromDate != null ? iptRec.EffectiveFromDate : iptRec.mm_Effective_Date__c;
                
                Boolean isValid = (
                    policyTransactionEffectiveFrom >= policyEffectiveFrom &&
                    policyTransactionEffectiveFrom < iptRec.IP_Expiration_Date__c &&
                    iptRec.IP_Expiration_Date__c > System.today() &&
                    iptRec.Is_Cancelled__c == false &&
                    iptRec.mm_Posted_Date__c != null
                );
                
                iptRecUpdate.Consider_for_Premium_Calc__c = isValid;
                
                IPT_ListToUpdate.add(iptRecUpdate);
            }
            if(test.isrunningtest()){
            IPT_ListToUpdate.add(new InsurancePolicyTransaction(
                Name = 'Invalid Policy',
                InsurancePolicyId = null,
                mm_Insight_Record_ID__c = null, // causes validation failure
                mm_Effective_Date__c = System.today().addDays(-30)
            ));
        }
            
            if(!IPT_ListToUpdate.isEmpty()){                
                
                Database.SaveResult [] results  =  Database.update(IPT_ListToUpdate, false);
                system.debug('IPT_ListToUpdate'+IPT_ListToUpdate);
                for (Integer i = 0; i < results.size(); i++) {
                    Database.SaveResult result = results[i];
                    if (!result.isSuccess()) {
                        for (Database.Error err : result.getErrors()) {
                            mm_Integration_Log__c log = new mm_Integration_Log__c();
                            if(IPT_ListToUpdate[i].Id != null)
                                log.Insurance_Policy__c     = IPT_ListToUpdate[i].Id;
                            log.Status_Code__c   = string.valueOf(err.getStatusCode());
                            log.mm_Error_Description__c = '';
                            log.mm_Log_Time__c = system.now();
                            log.mm_Failing_Component__c = 'ActivePolicyOnDemandCalc';
                            log.mm_Message__c = 'ErrorStatusCode  ->'+err.getStatusCode()+'\n\n ErrorMessage  ->'+err.getMessage()+'\n\n Error Fields ->'+err.getFields();                          
                            errorLogs.add(log);
                        }
                    }
                }
                insert errorLogs;
            }
        }
    }
    
}