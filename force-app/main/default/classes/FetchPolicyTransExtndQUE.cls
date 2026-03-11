/*****
* Created by Aakash Jain[28-10-2025]
* Test Class - FetchPolicyTransExtndQUE_Test
* Referenced From : FetchPolicyTransEXTDManualBCH
* batch Size 1 
* Description : Fetch PolicyTransaction EXTENDED by External PolicyTransactionId and do upsert based on external Id
* Author            Date            Description
* ==============================================================================================================================================================

*/

public class FetchPolicyTransExtndQUE implements Queueable, Database.AllowsCallouts{
    public integer policyTransInsightId;
    public string policyTransId;
    public FetchPolicyTransExtndQUE(integer policyTransInsightId,string policyTransId) {
        this.policyTransInsightId = policyTransInsightId;
        this.policyTransId = policyTransId;
    }
    public void execute(QueueableContext context) {
        List<Insight_API_Details__c> insightAPI=Insight_API_Details__c.getAll().values();
        String endpointPath = '/PolicyTransaction/GetEx';
        String httpMethod = 'POST'; 
        List<mm_Integration_Log__c> errorLogs = new List<mm_Integration_Log__c>();
        
        HttpRequest req=new HttpRequest();
        req.setMethod(httpMethod);
        if(!insightAPI.isEmpty()){
            req.setEndPoint(insightAPI[0].Insight_Endpoint__c+endpointPath);
            req.setHeader('INSIGHT-USERNAME', insightAPI[0].Insight_Username__c);
            req.setHeader('INSIGHT-PASSWORD', insightAPI[0].Insight_Password__c);    
        }
        req.setHeader('Content-Type', 'application/json'); 
        req.setTimeout(integer.valueOf(insightAPI[0].Request_Timeout__c));
        req.setBody(PolicyTransCoParticipantJsonBuilder.buildRequestBody(policyTransInsightId));
        String jsonResponse;
        Http http = new Http();
        HttpResponse res = http.send(req);
        system.debug('res->'+res);
        if(res.getStatusCode()==200)
        {
            jsonResponse=res.getBody();
            // jsonResponse = jsonResponse.replaceFirst('"PolicyTransaction":\\{', '"PolicyTransaction":{"ClientLastPaidDate":"2026-06-30",');
            
            system.debug('jsonResponse->'+jsonResponse);
            Map<String, Object> outerMap = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
            Map<String, Object> outerPolicyTransactionMap = (Map<String, Object>) outerMap.get('PolicyTransaction');
            Map<String, Object> innerPolicyTransactionMap = (Map<String, Object>) outerPolicyTransactionMap.get('PolicyTransaction');
            
            InsurancePolicyTransaction iptRecord = new InsurancePolicyTransaction();
            
            if(outerPolicyTransactionMap.get('ClientLastPaidDate') != null)
            {
                if (innerPolicyTransactionMap.get('IsFullyPaid') != null) iptRecord.mm_Is_Fully_Paid__c =(Boolean)innerPolicyTransactionMap.get('IsFullyPaid');
                if (innerPolicyTransactionMap.get('IsPaid') != null) iptRecord.mm_Is_Paid__c =(Boolean)innerPolicyTransactionMap.get('IsPaid');
                //if (innerPolicyTransactionMap.get('PostedWhen') != null) iptRecord.mm_Posted_Date__c =Date.valueOf((String)innerPolicyTransactionMap.get('PostedWhen'));
                if (outerPolicyTransactionMap.get('ClientLastPaidDate') != null)iptRecord.mm_Date_Paid__c =  Date.valueOf((String)outerPolicyTransactionMap.get('ClientLastPaidDate'));
                if (innerPolicyTransactionMap.get('IsCancelation') != null) iptRecord.Is_Cancelled__c =(Boolean)innerPolicyTransactionMap.get('IsCancelation');
                
                iptRecord.Id = policyTransId;
                system.debug('iptRecord->'+iptRecord);
                update iptRecord;
            }
            /*string accId = [SELECT Id,InsurancePolicy.NameInsuredId,InsurancePolicy.NameInsured.name FROM InsurancePolicyTransaction where id =: policyTransId  limit 1].InsurancePolicy.NameInsuredId;
            if (!String.isBlank(accId)) {
                UpdateAccountPolicyTimesQUE.UpdateAccountFlag(accId);
            } if(!string.isBlank(accId)){
                Account accToUpdateSyncTime = new Account();
                accToUpdateSyncTime.Id = accId;
                accToUpdateSyncTime.Policy_Sync_Time__c = System.now();
                accToUpdateSyncTime.Policy_Active_Time__c = system.now();
                Database.SaveResult[] results = Database.update(new List<Account>{accToUpdateSyncTime}, false);
                
                for (Database.SaveResult sr : results) {
                    if (!sr.isSuccess()) {
                        for (Database.Error err : sr.getErrors()) {
                            mm_Integration_Log__c log = new mm_Integration_Log__c();
                            log.mm_Log_Time__c = system.now();
                            log.mm_Failing_Component__c = 'FetchPolicyTransExtndQUE <-> update sync time on account';
                            log.mm_Message__c = 'Error Fields  ->'+err.getFields()+'\n\n Message ->'+err.getMessage()+'\n\n getStatusCode ->'+err.getStatusCode();
                            insert log;
                        }
                    }
                }
            }*/
        }else{
            mm_Integration_Log__c log = new mm_Integration_Log__c();
            log.Status_Code__c = String.valueOf(res.getStatusCode());
            log.mm_Error_Description__c = jsonResponse;
            log.Request_Endpoint__c = endpointPath;
            log.mm_Payload__c =  'requestBody->'+PolicyTransCoParticipantJsonBuilder.buildRequestBody(policyTransInsightId);
            log.mm_Log_Time__c = system.now();
            log.mm_Failing_Component__c = 'FetchPolicyTransactionExtdFromInsight <-> getPolicyTransactionExtendedDatafromInsight';
            insert log;
        }
        
    }
}