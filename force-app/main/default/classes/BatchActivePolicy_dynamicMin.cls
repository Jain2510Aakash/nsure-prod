global class BatchActivePolicy_dynamicMin implements Database.Batchable<SObject> {
    public integer minutes;
    global BatchActivePolicy_dynamicMin(integer minutes){
        this.minutes = minutes;
    }
    global Database.QueryLocator start(Database.BatchableContext bc) {
        dateTime modifiedDate = system.now().addMinutes(-minutes);
        return Database.getQueryLocator([SELECT InsurancePolicyId From InsurancePolicyTransaction where LastModifiedDate >: modifiedDate order by InsurancePolicyId ]);
        
    }
    global void execute(Database.BatchableContext bc, List<InsurancePolicyTransaction> IPTlist) {
        
        List<InsurancePolicy> insurancePolicyListToUpdate = new List<InsurancePolicy>();
        Set<Id> accountIdSet = new Set<Id>();
        Set<Id> InsurancePolicyIdSet = new Set<Id>();
        Set<Id> activeInsurancePolicyIdSet = new Set<Id>();
        Set<Id> inActiveInsurancePolicyIdSet = new Set<Id>();
        Map<Id, Boolean> policyHasCancelledMap = new Map<Id, Boolean>();
        Map<Id, Boolean> policyHasActiveTxnMap = new Map<Id, Boolean>();
        List<InsurancePolicy> insurancePolictList = new List<InsurancePolicy>();
        List<mm_Integration_Log__c> errorLogs = new List<mm_Integration_Log__c>();
        
        
        
        
        for(InsurancePolicyTransaction iptRec: IPTlist){
            InsurancePolicyIdSet.add(iptRec.InsurancePolicyId);
        }
        
        if(!InsurancePolicyIdSet.isEmpty()){
            insurancePolictList = [SELECT Id,Active_Policy__c,Expiry_Date__c,(Select Id,mm_Posted_Date__c,Active_IPT__c,InsurancePolicyId,Is_Cancelled__c,InsurancePolicy.NameInsuredId FROM InsurancePolicyTransactions where mm_Posted_Date__c!= null limit 200) From InsurancePolicy where Id IN: InsurancePolicyIdSet];
        }
        
        for (InsurancePolicy insurancePolicyRec : insurancePolictList) {
            system.debug('insurancePolicyRec.InsurancePolicyTransactions.size()->'+insurancePolicyRec.InsurancePolicyTransactions.size());
            if (insurancePolicyRec.InsurancePolicyTransactions.size() == 0) {
                system.debug('No Transactions');
                inActiveInsurancePolicyIdSet.add(insurancePolicyRec.Id);
            }else {
                system.debug('insurancePolicyRec.Expiry_Date__c->'+insurancePolicyRec.Expiry_Date__c);
                if(!(insurancePolicyRec.Expiry_Date__c > system.today())){
                    inActiveInsurancePolicyIdSet.add(insurancePolicyRec.Id);
                }else{
                    for(InsurancePolicyTransaction IPTRec : insurancePolicyRec.InsurancePolicyTransactions){
                        
                        system.debug('IPTRec->'+IPTRec);
                        
                        Id policyId = IPTRec.InsurancePolicyId;
                        if (policyId == null) continue;
                        system.debug('IPTRec.Is_Cancelled__c'+IPTRec.Is_Cancelled__c);
                        system.debug('IPTRec.Active_IPT__c'+IPTRec.Active_IPT__c);
                        system.debug('IPTRec.mm_Posted_Date__c'+IPTRec.mm_Posted_Date__c);
                        // Track if any transaction under this policy is cancelled
                        if (IPTRec.Is_Cancelled__c == true) {
                            system.debug('Cancelled');
                            policyHasCancelledMap.put(policyId, true);
                        }
                        
                        // Track if there's at least one active transaction (non-cancelled + valid)
                        if (IPTRec.Active_IPT__c == true && IPTRec.mm_Posted_Date__c != null &&  IPTRec.Is_Cancelled__c == false) {
                            system.debug('Active');
                            policyHasActiveTxnMap.put(policyId, true);
                        }else{
                            system.debug('InActive');
                            inActiveInsurancePolicyIdSet.add(insurancePolicyRec.Id);
                        }
                    }
                }
            }
        }
        system.debug('policyHasCancelledMap->'+policyHasCancelledMap);
        system.debug('policyHasActiveTxnMap->'+policyHasActiveTxnMap);
        system.debug('inActiveInsurancePolicyIdSet->'+policyHasActiveTxnMap);
        
        Set<Id> allPolicyIds = new Set<Id>();
        allPolicyIds.addAll(policyHasCancelledMap.keySet());
        allPolicyIds.addAll(policyHasActiveTxnMap.keySet());
        system.debug('allPolicyIds->'+allPolicyIds);
        
        for (Id policyId : allPolicyIds) {
            Boolean isCancelled = policyHasCancelledMap.get(policyId);
            Boolean hasActiveTxn = policyHasActiveTxnMap.get(policyId);
            system.debug('isCancelled->'+isCancelled);
            system.debug('hasActiveTxn->'+hasActiveTxn);
            
            if (isCancelled == true) {
                inActiveInsurancePolicyIdSet.add(policyId);
            } else if (hasActiveTxn == true) {
                activeInsurancePolicyIdSet.add(policyId);
            }
        }
        system.debug('inActiveInsurancePolicyIdSet->'+inActiveInsurancePolicyIdSet);
        system.debug('activeInsurancePolicyIdSet->'+activeInsurancePolicyIdSet);
        inActiveInsurancePolicyIdSet.removeAll(activeInsurancePolicyIdSet);
        for (Id policyId : activeInsurancePolicyIdSet) {
            insurancePolicyListToUpdate.add(new InsurancePolicy(Id = policyId, Active_Policy__c = true));
        }
        system.debug('insurancePolicyListToUpdate<->True'+insurancePolicyListToUpdate);
        system.debug('insurancePolicyListToUpdate<->True'+insurancePolicyListToUpdate.size());
        
        for (Id policyId : inActiveInsurancePolicyIdSet) {
            insurancePolicyListToUpdate.add(new InsurancePolicy(Id = policyId, Active_Policy__c = false));
        }
        system.debug('insurancePolicyListToUpdate<->False'+insurancePolicyListToUpdate);
        system.debug('insurancePolicyListToUpdate<->False'+insurancePolicyListToUpdate.size());
        
        if(!insurancePolicyListToUpdate.isEmpty()){
            Database.SaveResult [] results  =  Database.update(insurancePolicyListToUpdate, false);
            system.debug('insurancePolicyListToUpdate'+insurancePolicyListToUpdate);
            for (Integer i = 0; i < results.size(); i++) {
                Database.SaveResult result = results[i];
                if (!result.isSuccess()) {
                    for (Database.Error err : result.getErrors()) {
                        mm_Integration_Log__c log = new mm_Integration_Log__c();
                        if(insurancePolicyListToUpdate[i].Id != null)
                            log.Insurance_Policy__c     = insurancePolicyListToUpdate[i].Id;
                        log.Status_Code__c   = string.valueOf(err.getStatusCode());
                        log.mm_Error_Description__c = '';
                        log.mm_Log_Time__c = system.now();
                        log.mm_Failing_Component__c = 'BatchActivePolicyV1';
                        log.mm_Message__c = 'ErrorStatusCode  ->'+err.getStatusCode()+'\n\n ErrorMessage  ->'+err.getMessage()+'\n\n Error Fields ->'+err.getFields();                          
                        errorLogs.add(log);
                    }
                }
            }
            insert errorLogs;     
        }
    }
    
    
    global void finish(Database.BatchableContext bc) {}
}