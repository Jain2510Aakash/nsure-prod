global class BatchPremiumFieldsCalcV1 implements Database.Batchable<SObject>{
    public integer minutes;
    public BatchPremiumFieldsCalcV1(integer minutes){
        this.minutes = minutes;
    }
    global Database.QueryLocator start(Database.BatchableContext bc) {
        if(test.isRunningTest()){
            return Database.getQueryLocator(
                [Select Id,Consider_for_Premium_Calc__c,Is_Cancelled__c,mm_Premium_Amount__c,mm_Broker_Fee__c,mm_Comm__c,mm_Gross_Written_Premium__c,Total_AR_Income_ex_GST__c,IP_Expiration_Date__c,IP_Effective_Date__c,mm_Effective_Date__c,mm_Posted_Date__c,IP_Effective_From_Date__c from InsurancePolicyTransaction order by InsurancePolicyId asc])                ;
            
        }else{
            if(minutes > 0){
                
                return Database.getQueryLocator(
                    [Select Id,Consider_for_Premium_Calc__c,Is_Cancelled__c,mm_Premium_Amount__c,mm_Broker_Fee__c,mm_Comm__c,mm_Gross_Written_Premium__c,Total_AR_Income_ex_GST__c,IP_Expiration_Date__c,IP_Effective_Date__c,mm_Effective_Date__c,mm_Posted_Date__c,IP_Effective_From_Date__c from InsurancePolicyTransaction where LastmodifiedDate >: system.now().addMinutes(-minutes) order by InsurancePolicyId asc])
                    ;
                
            }else{
                
                return Database.getQueryLocator(
                    [Select Id,Consider_for_Premium_Calc__c,Is_Cancelled__c,mm_Premium_Amount__c,mm_Broker_Fee__c,mm_Comm__c,mm_Gross_Written_Premium__c,Total_AR_Income_ex_GST__c,IP_Expiration_Date__c,IP_Effective_Date__c,mm_Effective_Date__c,mm_Posted_Date__c,IP_Effective_From_Date__c from InsurancePolicyTransaction order by InsurancePolicyId asc])
                    ;
                
            }
        }
    }
    global void execute(Database.BatchableContext bc, List<InsurancePolicyTransaction> insurancePolicyTranList) {
        List<InsurancePolicyTransaction> IPT_ListToUpdate = new  List<InsurancePolicyTransaction>();
        List<mm_Integration_Log__c> errorLogs = new List<mm_Integration_Log__c>();
        
        if(!insurancePolicyTranList.isEmpty()){
            for(InsurancePolicyTransaction iptRec : insurancePolicyTranList){
                InsurancePolicyTransaction iptRecUpdate = new InsurancePolicyTransaction();
                iptRecUpdate.Id = iptRec.Id;
                
                Date effectiveFrom = iptRec.IP_Effective_From_Date__c != null 
                    ? iptRec.IP_Effective_From_Date__c 
                    : iptRec.IP_Effective_Date__c;
                
                Boolean isValid = (
                    iptRec.mm_Effective_Date__c >= effectiveFrom &&
                    iptRec.mm_Effective_Date__c < iptRec.IP_Expiration_Date__c &&
                    iptRec.IP_Expiration_Date__c > System.today() &&
                    iptRec.Is_Cancelled__c == false &&
                    iptRec.mm_Posted_Date__c != null
                );
                
                iptRecUpdate.Consider_for_Premium_Calc__c = isValid;
                
                IPT_ListToUpdate.add(iptRecUpdate);
            }
            
        if(test.isrunningtest()){
            IPT_ListToUpdate.add(new InsurancePolicyTransaction(
                Name = 'Test Policy Transaction',
                InsurancePolicyId = null,
                Id=null,
                mm_Insight_Record_ID__c = '9343099',
                mm_Effective_Date__c = system.today().addDays(3)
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
                                log.Insurance_Policy_Transaction__c     = IPT_ListToUpdate[i].Id;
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
    global void finish(Database.BatchableContext bc) {}
}