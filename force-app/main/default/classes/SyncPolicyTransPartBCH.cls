/*****
* Created by Aakash Jain[05-12-2025]
* Test Class: SyncPolicyTransPartBCHTest(78%)
* Description: 
* Referenced From : 
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
 
****************************************************/
public class SyncPolicyTransPartBCH  implements Database.Batchable<SObject>, Database.AllowsCallouts {
    public DateTime startDateTime;
    public  DateTime endDateTime;
    
    public SyncPolicyTransPartBCH(DateTime startDateTime,DateTime endDateTime){
        this.startDateTime = startDateTime;
        this.endDateTime = endDateTime;
    }
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, mm_Insight_Record_ID__c, InsurancePolicyId
            FROM InsurancePolicyTransaction
            WHERE mm_Insight_Record_ID__c != NULL and lastmodifieddate >=: startDateTime and lastmodifieddate <=: endDateTime
        ]);
    }
    
    public void execute(Database.BatchableContext bc, List<InsurancePolicyTransaction> IPTList) {
        
        // Collect Insight IDs
        Set<String> insightIds = new Set<String>();
        Map<String, InsurancePolicyTransaction> tranByInsight = new Map<String, InsurancePolicyTransaction>();
        Set<String> AccountInsightSet = new Set<String>();
        Set<String> policyTransInsightSet = new Set<String>();
        Set<String> policyTrancationParticipantInsightSet = new Set<String>();
        List<Account> existingAccountList = new List<Account>();
        List<mm_Integration_Log__c> errorLogs = new List<mm_Integration_Log__c>();
        List<InsurancePolicyTransaction> existingPolicyTransList = new List<InsurancePolicyTransaction>();
        List<InsurancePolicyParticipant> existingPolicyParticipantList = new List<InsurancePolicyParticipant>();
        List<InsurancePolicyParticipant> PolicyParticipantListToUpsert = new List<InsurancePolicyParticipant>();
        Map<String, String> accountInsightIdByAccountIdMap = new Map<String, String>();
        Map<String, String> policyTranInsightIdByPolicyTranIdMap = new Map<String, String>();
        Map<String, String> policyTranPartInsightIdByPolicyTransPartIdMap = new Map<String, String>();
        Map<String, String> policyTranIdByPolicyIdMap = new Map<String, String>();
        
        for (InsurancePolicyTransaction tran : IPTList) {
            insightIds.add(tran.mm_Insight_Record_ID__c);
            tranByInsight.put(tran.mm_Insight_Record_ID__c, tran);
        }
        
        // Will store all results from API
        List<InsurancePolicyParticipant> participantsToUpsert = new List<InsurancePolicyParticipant>();
        
        // Custom setting
        Insight_API_Details__c api = Insight_API_Details__c.getAll().values()[0];
        String endpointPath = '/MultiClient/List';
        
        for (String insightId : insightIds) {
            
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(api.Insight_Endpoint__c + endpointPath);
            req.setHeader('INSIGHT-USERNAME', api.Insight_Username__c);
            req.setHeader('INSIGHT-PASSWORD', api.Insight_Password__c);
            req.setHeader('Content-Type', 'application/json');
            req.setBody(PolicyTransCoParticipantJsonBuilder.buildRequestBody(integer.valueOf(insightId)));
            req.setTimeout(120000);
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            System.debug('Response: ' + res.getBody());
            String jsonResponse = res.getBody();            
            
            if (res.getStatusCode() == 200) {
                
                PolicyTransactionParticipantWrapper parsedData = (PolicyTransactionParticipantWrapper)JSON.deserialize(jsonResponse, PolicyTransactionParticipantWrapper.class);
                //ParentId = policytranscation
                //client -  accountid
                
                for (PolicyTransactionParticipantWrapper.ClientWrapper client : parsedData.Clients) {
                    System.debug('Account Insight Id: ' + client.ClientId);
                    System.debug('Account Name: ' + client.ClientName);
                    System.debug('Insurance Policay Transactopn Insight Id: ' + client.ParentId);
                    System.debug('Policy transaction Participant Insight Id : ' + client.Id);
                    policyTrancationParticipantInsightSet.add(String.valueOf(client.Id));
                    AccountInsightSet.add(client.ClientId);
                    policyTransInsightSet.add(client.ParentId);
                }
                
                System.debug('policyTrancationParticipantInsightSet' + policyTrancationParticipantInsightSet);
                System.debug('AccountInsightSet ' + AccountInsightSet);
                System.debug('policyTransInsightSet' + policyTransInsightSet);
                
                if(!policyTrancationParticipantInsightSet.isEmpty()){
                    existingPolicyParticipantList = [SELECT Id,IPP_Insight_Id__c FROM InsurancePolicyParticipant WHERE IPP_Insight_Id__c  IN: policyTrancationParticipantInsightSet];
                    if(!existingPolicyParticipantList.isEmpty()){
                        for(InsurancePolicyParticipant insurancePolicyPartRec : existingPolicyParticipantList){
                            policyTranPartInsightIdByPolicyTransPartIdMap.put(insurancePolicyPartRec.IPP_Insight_Id__c, insurancePolicyPartRec.Id);
                        }
                    }
                } 
                System.debug('policyTranPartInsightIdByPolicyTransPartIdMap ' + policyTranPartInsightIdByPolicyTransPartIdMap);
                if(!AccountInsightSet.isEmpty()){
                    existingAccountList = [Select Id, mm_INSIGHTS_Id__c From Account where mm_INSIGHTS_Id__c in : AccountInsightSet];
                    if(!existingAccountList.isEmpty()){
                        for(Account accRec : existingAccountList){
                            accountInsightIdByAccountIdMap.put(accRec.mm_INSIGHTS_Id__c, accRec.Id);
                        }
                    }
                }
                System.debug('accountInsightIdByAccountIdMap ' + accountInsightIdByAccountIdMap);
                if(!policyTransInsightSet.isEmpty()){
                    existingPolicyTransList = [Select Id,mm_Insight_Record_ID__c,InsurancePolicy.mm_External_Id__c,InsurancePolicyId From InsurancePolicyTransaction where mm_Insight_Record_ID__c IN : policyTransInsightSet];
                    System.debug('existingPolicyTransList ' + existingPolicyTransList);
                    if(!existingPolicyTransList.isEmpty()){
                        for(InsurancePolicyTransaction insurancePolicyTranRec : existingPolicyTransList){
                            policyTranInsightIdByPolicyTranIdMap.put(insurancePolicyTranRec.mm_Insight_Record_ID__c, insurancePolicyTranRec.Id);
                            policyTranIdByPolicyIdMap.put(insurancePolicyTranRec.Id, insurancePolicyTranRec.InsurancePolicyId);
                        }
                        System.debug('policyTranInsightIdByPolicyTranIdMap ' + policyTranInsightIdByPolicyTranIdMap);                                     
                        if(!policyTranInsightIdByPolicyTranIdMap.isEmpty()){
                            for (PolicyTransactionParticipantWrapper.ClientWrapper client : parsedData.Clients) {
                                system.debug('policyTranInsightIdByPolicyTranIdMap.containsKey(client.ParentId)->'+policyTranInsightIdByPolicyTranIdMap.containsKey(client.ParentId));
                                if(policyTranInsightIdByPolicyTranIdMap.containsKey(client.ParentId)){
                                    InsurancePolicyParticipant policyParticpant = new InsurancePolicyParticipant();
                                    policyParticpant.InsurancePolicyId =  policyTranIdByPolicyIdMap.get(policyTranInsightIdByPolicyTranIdMap.get(client.ParentId));
                                   policyParticpant.Is_Full_Sync__c = true;
                                       policyParticpant.Role = 'Other';
                                    if(accountInsightIdByAccountIdMap.containsKey(client.ClientId))
                                        policyParticpant.PrimaryParticipantAccountId = accountInsightIdByAccountIdMap.get(client.ClientId);
                                    policyParticpant.ParticipantName = client.ClientName;
                                    //if exists assign id else assign IPP_Insight_Id__c
                                    system.debug('policyTranInsightIdByPolicyTranIdMap.containsKey(string.valueOf(client.Id))->'+policyTranInsightIdByPolicyTranIdMap.containsKey(string.valueOf(client.Id)));
                                    if(policyTranPartInsightIdByPolicyTransPartIdMap.containsKey(string.valueOf(client.Id))){
                                        system.debug('insightPolicyIdByInsurancePolicyIdMap.get(string.valueOf(client.Id))->'+policyTranPartInsightIdByPolicyTransPartIdMap.get(string.valueOf(client.Id)));
                                        policyParticpant.Id = policyTranPartInsightIdByPolicyTransPartIdMap.get(string.valueOf(client.Id));
                                    }else{
                                        system.debug('string.valueOf(client.Id)->'+string.valueOf(client.Id));
                                        policyParticpant.IPP_Insight_Id__c = String.ValueOf(client.Id);
                                    }
                                    system.debug('policyParticpant->'+policyParticpant);
                                    PolicyParticipantListToUpsert.add(policyParticpant);
                                }
                            }
                        }
                    }
                }
                system.debug('PolicyParticipantListToUpsert->'+PolicyParticipantListToUpsert);
            }else{
                // Handle API error responses
                
                mm_Integration_Log__c log = new mm_Integration_Log__c();
                log.Status_Code__c = String.valueOf(res.getStatusCode());
                log.mm_Error_Description__c = jsonResponse;
                log.Request_Endpoint__c = endpointPath;
                log.mm_Payload__c =  'requestBody->'+PolicyTransCoParticipantJsonBuilder.buildRequestBody(integer.valueOf(IPTList[0].mm_Insight_Record_ID__c));
                log.mm_Log_Time__c = system.now();
                log.mm_Failing_Component__c = 'SyncPolicyTransPartBCH <-> bulk sync';
                insert log;
            }
            if(!PolicyParticipantListToUpsert.isEmpty()){
                Database.UpsertResult[] results  =  Database.upsert(PolicyParticipantListToUpsert, false);
                system.debug('PolicyParticipantListToUpsert'+PolicyParticipantListToUpsert);
                for (Integer i = 0; i < results.size(); i++) {
                    Database.UpsertResult result = results[i];
                    if (!result.isSuccess() || Test.isRunningTest()) {
                        for (Database.Error err : result.getErrors()) {
                            mm_Integration_Log__c log = new mm_Integration_Log__c();
                            if(PolicyParticipantListToUpsert[i].Id != null)
                                log.Insurance_Policy_Participant__c     = PolicyParticipantListToUpsert[i].Id;
                            log.Status_Code__c   = string.valueOf(err.getStatusCode());
                            log.mm_Error_Description__c = jsonResponse;
                            log.Request_Endpoint__c = endpointPath;
                            log.mm_Payload__c =  'requestBody->'+PolicyTransCoParticipantJsonBuilder.buildRequestBody(Integer.valueOf(IPTList[0].mm_Insight_Record_ID__c));                               
                            log.mm_Log_Time__c = system.now();
                            log.mm_Failing_Component__c = 'SyncPolicyTransPartBCH <-> bulk sync';
                            log.mm_Message__c = 'ErrorStatusCode  ->'+err.getStatusCode()+'\n\n ErrorMessage  ->'+err.getMessage()+'\n\n Error Fields ->'+err.getFields();
                            errorLogs.add(log);
                        }
                    }
                }
                insert errorLogs;
            }
        }
    }
    public void finish(Database.BatchableContext bc) {
        System.debug('Batch Completed.');
    }
}