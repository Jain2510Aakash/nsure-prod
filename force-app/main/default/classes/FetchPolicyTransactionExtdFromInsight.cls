/*****
* Created by Sunil [4-July-2025]
* Test Class: FetchPolicyTransExtdFromInsightTest
* Description: Gets the Policy Transaction Extended API for the policy transaction whose payments are not being processed 
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================

*/

public class FetchPolicyTransactionExtdFromInsight {
    
    public static void getPolicyTransactionExtendedDatafromInsight(integer policyTransInsightId,string policyTransId){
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
        try {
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
        catch(Exception ex)
        {
            mm_Integration_Log__c log = new mm_Integration_Log__c();
            log.Request_Endpoint__c = endpointPath;
            log.mm_Payload__c =  'requestBody->'+PolicyTransCoParticipantJsonBuilder.buildRequestBody(policyTransInsightId);
            log.mm_Log_Time__c = system.now();
            log.mm_Failing_Component__c = 'FetchPolicyTransactionExtdFromInsight <-> getPolicyTransactionExtendedDatafromInsight';
            log.mm_Message__c = 'ErrorMessage  ->'+ex.getMessage()+'\n\n Error line ->'+ex.getLineNumber()+'\n\n Stack Trace ->'+ex.getStackTraceString()+'\n\ngetCause->'+ex.getCause();
            insert log;
            //  System.debug('Callout Error: ' + ex.getMessage());
        }
    }
}