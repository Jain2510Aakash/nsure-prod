/*****
* Created by Aakash Jain[05-12-2025]
* Test Class: SyncPolicyQueueTest(81%)
* Description: 
* Referenced From : 
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
 
****************************************************/
public class SyncPolicyQueue  implements Queueable, Database.AllowsCallouts{
    public string endpoint;
    public string jsonBodyToSend;
    public static List<Insight_API_Details__c> insightAPI = Insight_API_Details__c.getall().values();
    public static String httpMethod = 'POST'; 
    public static Set<String> policyExternalIdSet = new Set<String>();
    
    public SyncPolicyQueue(string endpoint,string jsonBodyToSend) {
        this.endpoint = endpoint;
        this.jsonBodyToSend = jsonBodyToSend;
    }
    
    public void execute(QueueableContext context) {
        Set<String> clientIdsSet = new Set<string>();
        Set<String> policyInsightIdSet = new Set<string>();
        Set<String> policyInsurerIdSet  = new Set<String>();
        List<InsurancePolicy> existingInsurancePolicy = new List<InsurancePolicy>();
        List<Account> insuredAccntList = new List<Account>();
        List<Account> accountList = new List<Account>();
        List<InsurancePolicy> IPListToUpsert = new List<InsurancePolicy>();
        List<mm_Integration_Log__c> errorLogs = new List<mm_Integration_Log__c>();
        Map<String,String> insuredIdByAccntIdMap = new Map<string,string>();
        Map<String, String> clientIdByAccountIdMap = new Map<String, String>();
        Map<String, String> insightPolicyIdByInsurancePolicyIdMap = new Map<String, String>();
        
        HttpRequest req = new HttpRequest();
        req.setMethod(httpMethod);
        if(!insightAPI.isEmpty()){
            req.setEndPoint(insightAPI[0].Insight_Endpoint__c+endpoint);
            req.setHeader('INSIGHT-USERNAME', insightAPI[0].Insight_Username__c); 
            req.setHeader('INSIGHT-PASSWORD', insightAPI[0].Insight_Password__c);
            req.setTimeout(integer.valueOf(insightAPI[0].Request_Timeout__c));       
            req.setHeader('Content-Type', 'application/json');
            req.setBody(jsonBodyToSend);
        }
        Http http = new Http();
        HttpResponse res = http.send(req);
        System.debug('Response: ' + res.getBody());
        String jsonResponse = res.getBody();
        if(res.getStatusCode() == 200){
            // check for PageNumber
            Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(jsonResponse);
            
            // Extract PageCount
            Integer pageCount = (Integer) parsed.get('PageCount');
            //Integer pageNumber = (Integer) parsed.get('PageNumber');
            
            if(PageCount > 1){
                Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(jsonBodyToSend);
                
                String updatedFrom = (String) jsonMap.get('UpdatedWhenFrom');
                String updatedTo   = (String) jsonMap.get('UpdatedWhenTo');
                integer RowsPerPage = (integer) jsonMap.get('RowsPerPage');
                System.debug('UpdatedWhenFrom => ' + updatedFrom);
                System.debug('UpdatedWhenTo   => ' + updatedTo);
                System.debug('RowsPerPage   => ' + RowsPerPage);
                List<String> jsonBodyList = new List<String>();
                for(integer PageNumber = 1 ; PageNumber <= pageCount; PageNumber++){
                    string jsonBody = SyncControllerJsonBuilder.generatePolicyJsonPageNumberwise(updatedFrom, updatedTo, RowsPerPage, PageNumber);
                    jsonBodyList.add(jsonBody);
                }
                system.debug('jsonBodyList->'+jsonBodyList);
                
                if(!jsonBodyList.isEmpty() && !Test.isRunningTest()){
                    //for(String jsonBodyRec : jsonBodyList){
                    //System.enqueueJob(new SyncPolicyQueuePagewiseQueue(endpoint,jsonBodyRec));
                    // Only enqueue the first job
                    System.enqueueJob(new SyncPolicyQueuePagewiseQueue(endpoint, jsonBodyList[0],jsonBodyList, 0));
                    
                    //}
                }
                
            }
            else{
                PolicyWrapper wrapper = (PolicyWrapper)JSON.deserialize(jsonResponse, PolicyWrapper.class);
                system.debug('wrapper->'+wrapper);
                Map<String,string> clientIdByClientName = new Map<string, String>();
                Map<String,string> clientIdByClientPhone = new Map<string, String>();
                Map<String,string> clientIdByClientEmail = new Map<string, String>();
                
                for (PolicyWrapper.PolicyRecord record : wrapper.Results) {
                    system.debug('record->'+record);
                    clientIdsSet.add(string.valueOf(record.ClientId));
                    clientIdByClientName.put(string.valueOf(record.ClientId),string.valueOf(record.ClientName));
                    clientIdByClientPhone.put(string.valueOf(record.ClientId),string.valueOf(record.ClientTelephone));
                    clientIdByClientEmail.put(string.valueOf(record.ClientId),string.valueOf(record.ClientEmail));
                    
                    policyInsightIdSet.add(string.valueOf(record.Id));
                    policyInsurerIdSet.add(string.valueOf(record.InsurerId));
                }
                system.debug('clientIdsSet->'+clientIdsSet);
                system.debug('policyInsightIdSet->'+policyInsightIdSet);
                system.debug('policyInsurerIdSet->'+policyInsurerIdSet);
                
                if(!policyInsightIdSet.isEmpty()){
                    existingInsurancePolicy = [Select Id,mm_External_Id__c From InsurancePolicy where mm_External_Id__c IN : policyInsightIdSet];
                    system.debug('existingInsurancePolicy->'+existingInsurancePolicy);
                    if(!existingInsurancePolicy.isEmpty()){
                        for(InsurancePolicy poliyRec : existingInsurancePolicy){
                            insightPolicyIdByInsurancePolicyIdMap.put(poliyRec.mm_External_Id__c, poliyRec.Id);
                        }
                    }
                }
                system.debug('insightPolicyIdByInsurancePolicyIdMap->'+insightPolicyIdByInsurancePolicyIdMap);
                
                if(!policyInsurerIdSet.isEmpty()){
                    system.debug('PolicyInsuredIdSet->'+policyInsurerIdSet);
                    insuredAccntList = [Select Id, mm_INSIGHTS_Id__c From Account where mm_INSIGHTS_Id__c in : policyInsurerIdSet];
                    system.debug('insuredAccountList->'+insuredAccntList);
                    if(!insuredAccntList.isEmpty()){
                        for(Account acc : insuredAccntList){ 
                            insuredIdByAccntIdMap.put(acc.mm_INSIGHTS_Id__c,acc.Id);
                            system.debug('acc.mm_INSIGHTS_Id__c->'+acc.mm_INSIGHTS_Id__c);
                            system.debug('acc.Id->'+acc.Id);           
                        }       
                    }
                }
                system.debug('policyInsurerIdSet->'+policyInsurerIdSet);

                if(!clientIdsSet.isEmpty()){
                    accountList = [Select Id, mm_INSIGHTS_Id__c From Account where mm_INSIGHTS_Id__c in : clientIdsSet];
                    system.debug('accountList->'+accountList);
                    
                    
                    if(!accountList.isEmpty()){
                        for(Account acc : accountList){
                            clientIdByAccountIdMap.put(acc.mm_INSIGHTS_Id__c, acc.Id);
                            system.debug('acc.mm_INSIGHTS_Id__c->'+acc.mm_INSIGHTS_Id__c);
                            system.debug('acc.Id->'+acc.Id);
                        }
                        
                        List<Account> accountsToInsert = new List<Account>();
                        Set<String> missingClientIds = new Set<String>(clientIdsSet);
                        missingClientIds.removeAll(clientIdByAccountIdMap.keySet());
                        
                        for (String clientIdFromInsight : missingClientIds) {
                            Account acc = new Account();
                            acc.Name = clientIdByClientName.get(clientIdFromInsight) != null? clientIdByClientName.get(clientIdFromInsight) : clientIdFromInsight;
                            acc.Phone = clientIdByClientPhone.get(clientIdFromInsight) != null? clientIdByClientPhone.get(clientIdFromInsight) : clientIdFromInsight;
                            acc.mm_Account_Email__c = clientIdByClientEmail.get(clientIdFromInsight) != null? clientIdByClientEmail.get(clientIdFromInsight) : '';
                            //acc.PersonEmail = clientIdByClientEmail.get(clientIdFromInsight) != null? clientIdByClientEmail.get(clientIdFromInsight) : '';
                            acc.mm_INSIGHTS_Id__c = clientIdFromInsight;
                            acc.Is_Full_Sync__c = true;
                            accountsToInsert.add(acc);
                        }
                        if(!accountsToInsert.isEmpty()){
                            Database.UpsertResult[] results  =  Database.upsert(accountsToInsert, false);
                            system.debug('accountsToInsert'+accountsToInsert);
                            
                            for (Integer i = 0; i < results.size(); i++) {
                                Database.UpsertResult result = results[i];
                                
                                if (!result.isSuccess()) {
                                    for (Database.Error err : result.getErrors()) {
                                        mm_Integration_Log__c log = new mm_Integration_Log__c();
                                        if(accountsToInsert[i].Id != null)
                                            log.Account__c	 = accountsToInsert[i].Id;
                                        log.Status_Code__c   = string.valueOf(err.getStatusCode());
                                        log.mm_Error_Description__c = jsonResponse;
                                        log.Request_Endpoint__c = endpoint;
                                        log.mm_Payload__c =  'requestBody->'+jsonBodyToSend;                               
                                        log.mm_Log_Time__c = system.now();
                                        log.mm_Failing_Component__c = 'SyncPolicyQueue <-> Error while inserting account';
                                        log.mm_Message__c = 'ErrorStatusCode  ->'+err.getStatusCode()+'\n\n ErrorMessage  ->'+err.getMessage()+'\n\n Error Fields ->'+err.getFields();
                                        errorLogs.add(log);
                                    }
                                }else{
                                    String insightId = accountsToInsert[i].mm_INSIGHTS_Id__c;
                                    Id newAccId = result.getId();     // or accountsToInsert[i].Id
                                    clientIdByAccountIdMap.put(insightId, newAccId);           
                                }
                            }
                        }
                        system.debug('clientIdByAccountIdMap->'+clientIdByAccountIdMap);
                        if(!clientIdByAccountIdMap.isEmpty()){
                            for (PolicyWrapper.PolicyRecord record : wrapper.Results) {
                                system.debug('record.IsLatestTransactionPosted->'+record.IsLatestTransactionPosted);
                                if(clientIdByAccountIdMap.ContainsKey(String.ValueOf(record.ClientId)) && record.PolicyNumber != null && String.isNotBlank(record.PolicyNumber) ){
                                    InsurancePolicy IPrecToInsert = new InsurancePolicy();
                                    IPrecToInsert.Is_Full_Sync__c = true;
                                    if(record.PolicyNumber !=null) IPrecToInsert.Name = record.PolicyNumber;
                                    IPrecToInsert.NameInsuredId = clientIdByAccountIdMap.get(String.ValueOf(record.ClientId));
                                    if(record.Balance !=null) IPrecToInsert.mm_Balance_Due__c = record.Balance;
                                    if(record.Description !=null) IPrecToInsert.PolicyDescription = record.Description;
                                    if(record.TypeDescription !=null) IPrecToInsert.mm_Type_Description__c = record.TypeDescription;
                                    IPrecToInsert.EffectiveDate = record.EffectiveDate;
                                    IPrecToInsert.EffectiveFromDate = record.FromDate;
                                    IPrecToInsert.EffectiveToDate = record.ToDate;
                                    if(record.Insured !=null) IPrecToInsert.mm_Insured_Name_for_Policy__c = record.Insured;
                                    if(record.NumTransactions !=null) IPrecToInsert.mm_Number_of_Transactions__c = record.NumTransactions;
                                    IPrecToInsert.mm_Is_Instalment_Policy__c = record.IsInstalmentPolicy;
                                    if(record.Period !=null) IPrecToInsert.mm_Period__c = record.Period;
                                    IPrecToInsert.mm_Has_Coinsurance__c = record.HasCoinsurance;
                                    IPrecToInsert.mm_Has_Multipleclient__c = record.HasMultiClient;
                                    if(record.StandardIndustryCode !=null) IPrecToInsert.mm_Standard_Industry_Code__c = record.StandardIndustryCode;                                    IPrecToInsert.ReferencePolicyNumber = record.PolicyNumber;
                                    if(record.PolicyNumber !=null) IPrecToInsert.ReferencePolicyNumber = record.PolicyNumber;
                                    if(record.PolicyNumber !=null) IPrecToInsert.mm_CBN_Policy_Number__c = record.PolicyNumber;               
                                    if(record.ClassOfRisk != null && record.ClassOfRiskId != null && record.InsurerId != null)
                                        IPrecToInsert.ProductId = FetchPolicyFromInsight.getClassofRiskIdSF(record.ClassOfRisk, record.ClassOfRiskId, record.InsurerId);
                                    if(record.PolicyTeamId != null && FetchPolicyFromInsight.getPolicyTeamIdSF(record.PolicyTeamId) != null){
                                        IPrecToInsert.PolicyTeamId__c = FetchPolicyFromInsight.getPolicyTeamIdSF(record.PolicyTeamId);                                       
                                    }
                                    if(record.ToDate != null){    
                                        IPrecToInsert.ExpirationDate = DateTime.newInstance(record.ToDate, Time.newInstance(0, 0, 0, 0));
                                    }
                                    if(record.InsurerId != null && insuredIdByAccntIdMap.containsKey(String.ValueOf(record.InsurerId))){    
                                        IPrecToInsert.mm_Insurer__c = insuredIdByAccntIdMap.get(String.ValueOf(record.InsurerId));
                                    }
                                    
                                    if (insightPolicyIdByInsurancePolicyIdMap.containsKey(String.valueOf(record.Id))) {
                                        // Record exists → update allowed
                                        IPrecToInsert.Id = insightPolicyIdByInsurancePolicyIdMap.get(String.valueOf(record.Id));
                                        IPrecToInsert.IsLatestTransactionPosted__c = record.IsLatestTransactionPosted;
                                        
                                    } else {
                                        // New record → create only if IsLatestTransactionPosted = true
                                        if (!record.IsLatestTransactionPosted) {
                                            system.debug('Skipping NEW Policy creation because IsLatestTransactionPosted = false for External Id: ' + record.Id);
                                            continue;
                                        }
                                        
                                        IPrecToInsert.mm_External_Id__c = String.ValueOf(record.Id);
                                    }
                                    
                                    policyExternalIdSet.add(String.ValueOf(record.Id));
                                    system.debug('IPrecToInsert->'+IPrecToInsert);
                                    IPListToUpsert.add(IPrecToInsert);
                                    system.debug('policyExternalIdSet->'+policyExternalIdSet);
                                }
                            }
                        }
                    }
                    else{
                        List<Account> accountsToInsert = new List<Account>();
                        Set<String> missingClientIds = new Set<String>(clientIdsSet);
                        
                        for (String clientIdFromInsight : missingClientIds) {
                            Account acc = new Account();
                            acc.Name = clientIdByClientName.get(clientIdFromInsight) != null? clientIdByClientName.get(clientIdFromInsight) : clientIdFromInsight;
                            acc.Phone = clientIdByClientPhone.get(clientIdFromInsight) != null? clientIdByClientPhone.get(clientIdFromInsight) : clientIdFromInsight;
                            acc.mm_Account_Email__c = clientIdByClientEmail.get(clientIdFromInsight) != null? clientIdByClientEmail.get(clientIdFromInsight) : '';
                            //acc.PersonEmail = clientIdByClientEmail.get(clientIdFromInsight) != null? clientIdByClientEmail.get(clientIdFromInsight) : '';
                            acc.mm_INSIGHTS_Id__c = clientIdFromInsight;
                            acc.Is_Full_Sync__c = true;
                            accountsToInsert.add(acc);
                        }
                        if(!accountsToInsert.isEmpty()){
                            Database.UpsertResult[] results  =  Database.upsert(accountsToInsert, false);
                            system.debug('accountsToInsert'+accountsToInsert);
                            
                            for (Integer i = 0; i < results.size(); i++) {
                                Database.UpsertResult result = results[i];
                                system.debug('result.isSuccess()->'+result.isSuccess());
                                if (!result.isSuccess()) {
                                    for (Database.Error err : result.getErrors()) {
                                        mm_Integration_Log__c log = new mm_Integration_Log__c();
                                        if(accountsToInsert[i].Id != null)
                                            log.Account__c	 = accountsToInsert[i].Id;
                                        log.Status_Code__c   = string.valueOf(err.getStatusCode());
                                        log.mm_Error_Description__c = jsonResponse;
                                        log.Request_Endpoint__c = endpoint;
                                        log.mm_Payload__c =  'requestBody->'+jsonBodyToSend;                               
                                        log.mm_Log_Time__c = system.now();
                                        log.mm_Failing_Component__c = 'SyncPolicyQueue <-> Error while inserting account';
                                        log.mm_Message__c = 'ErrorStatusCode  ->'+err.getStatusCode()+'\n\n ErrorMessage  ->'+err.getMessage()+'\n\n Error Fields ->'+err.getFields();
                                        errorLogs.add(log);
                                    }
                                }else{
                                    String insightId = accountsToInsert[i].mm_INSIGHTS_Id__c;
                                    Id newAccId = result.getId();     // or accountsToInsert[i].Id
                                    clientIdByAccountIdMap.put(insightId, newAccId);   
                                    system.debug('clientIdByAccountIdMap->'+clientIdByAccountIdMap);
                                }
                            }
                        }
                        system.debug('clientIdByAccountIdMap->'+clientIdByAccountIdMap);

                        if(!clientIdByAccountIdMap.isEmpty()){
                            for (PolicyWrapper.PolicyRecord record : wrapper.Results) {
                                system.debug('record.IsLatestTransactionPosted->'+record.IsLatestTransactionPosted);
                                if(clientIdByAccountIdMap.ContainsKey(String.ValueOf(record.ClientId)) && record.PolicyNumber != null && String.isNotBlank(record.PolicyNumber) ){
                                    InsurancePolicy IPrecToInsert = new InsurancePolicy();
                                    IPrecToInsert.Is_Full_Sync__c = true;
                                    if(record.PolicyNumber !=null) IPrecToInsert.Name = record.PolicyNumber;
                                    IPrecToInsert.NameInsuredId = clientIdByAccountIdMap.get(String.ValueOf(record.ClientId));
                                    if(record.Balance !=null) IPrecToInsert.mm_Balance_Due__c = record.Balance;
                                    if(record.Description !=null) IPrecToInsert.PolicyDescription = record.Description;
                                    if(record.TypeDescription !=null) IPrecToInsert.mm_Type_Description__c = record.TypeDescription;
                                    IPrecToInsert.EffectiveDate = record.EffectiveDate;
                                    IPrecToInsert.EffectiveFromDate = record.FromDate;
                                    IPrecToInsert.EffectiveToDate = record.ToDate;
                                    if(record.Insured !=null) IPrecToInsert.mm_Insured_Name_for_Policy__c = record.Insured;
                                    if(record.NumTransactions !=null) IPrecToInsert.mm_Number_of_Transactions__c = record.NumTransactions;
                                    IPrecToInsert.mm_Is_Instalment_Policy__c = record.IsInstalmentPolicy;
                                    if(record.Period !=null) IPrecToInsert.mm_Period__c = record.Period;
                                    IPrecToInsert.mm_Has_Coinsurance__c = record.HasCoinsurance;
                                    IPrecToInsert.mm_Has_Multipleclient__c = record.HasMultiClient;
                                    if(record.StandardIndustryCode !=null) IPrecToInsert.mm_Standard_Industry_Code__c = record.StandardIndustryCode;                                    IPrecToInsert.ReferencePolicyNumber = record.PolicyNumber;
                                    if(record.PolicyNumber !=null) IPrecToInsert.ReferencePolicyNumber = record.PolicyNumber;
                                    if(record.PolicyNumber !=null) IPrecToInsert.mm_CBN_Policy_Number__c = record.PolicyNumber;               
                                    if(record.ClassOfRisk != null && record.ClassOfRiskId != null && record.InsurerId != null)
                                        IPrecToInsert.ProductId = FetchPolicyFromInsight.getClassofRiskIdSF(record.ClassOfRisk, record.ClassOfRiskId, record.InsurerId);
                                    if(record.PolicyTeamId != null && FetchPolicyFromInsight.getPolicyTeamIdSF(record.PolicyTeamId) != null){
                                        IPrecToInsert.PolicyTeamId__c = FetchPolicyFromInsight.getPolicyTeamIdSF(record.PolicyTeamId);                                       
                                    }
                                    if(record.ToDate != null){    
                                        IPrecToInsert.ExpirationDate = DateTime.newInstance(record.ToDate, Time.newInstance(0, 0, 0, 0));
                                    }
                                    if(record.InsurerId != null && insuredIdByAccntIdMap.containsKey(String.ValueOf(record.InsurerId))){    
                                        IPrecToInsert.mm_Insurer__c = insuredIdByAccntIdMap.get(String.ValueOf(record.InsurerId));
                                    }
                                    
                                    if (insightPolicyIdByInsurancePolicyIdMap.containsKey(String.valueOf(record.Id))) {
                                        // Record exists → update allowed
                                        IPrecToInsert.Id = insightPolicyIdByInsurancePolicyIdMap.get(String.valueOf(record.Id));
                                        IPrecToInsert.IsLatestTransactionPosted__c = record.IsLatestTransactionPosted;
                                        
                                    } else {
                                        // New record → create only if IsLatestTransactionPosted = true
                                        if (!record.IsLatestTransactionPosted) {
                                            system.debug('Skipping NEW Policy creation because IsLatestTransactionPosted = false for External Id: ' + record.Id);
                                            continue;
                                        }
                                        
                                        IPrecToInsert.mm_External_Id__c = String.ValueOf(record.Id);
                                    }
                                    
                                    system.debug('IPrecToInsert->'+IPrecToInsert);
                                    IPListToUpsert.add(IPrecToInsert);
                                }
                            }
                            
                        }
                    }
                }
            }
            
        }else{
            mm_Integration_Log__c log = new mm_Integration_Log__c();
            log.Status_Code__c = String.valueOf(res.getStatusCode());
            log.mm_Error_Description__c = jsonResponse;
            log.Request_Endpoint__c = endpoint;
            log.mm_Payload__c =  'requestBody->'+jsonBodyToSend;
            log.mm_Log_Time__c = system.now();
            log.mm_Failing_Component__c = 'SyncPolicyQueue <-> SyncPolicyQueue';
        }
        if(!IPListToUpsert.isEmpty()){
            Database.UpsertResult[] results  =  Database.upsert(IPListToUpsert, false);
            system.debug('IPListToUpsert'+IPListToUpsert);
            
            for (Integer i = 0; i < results.size(); i++) {
                Database.UpsertResult result = results[i];
                
                if (!result.isSuccess()) {
                    for (Database.Error err : result.getErrors()) {
                        mm_Integration_Log__c log = new mm_Integration_Log__c();
                        if(IPListToUpsert[i].Id != null)
                            log.Insurance_Policy__c = IPListToUpsert[i].Id;
                        log.Status_Code__c   = string.valueOf(err.getStatusCode());
                        log.mm_Error_Description__c = jsonResponse;
                        log.Request_Endpoint__c = endpoint;
                        log.mm_Payload__c =  'requestBody->'+jsonBodyToSend;                               
                        log.mm_Log_Time__c = system.now();
                        log.mm_Failing_Component__c = 'SyncPolicyQueue <-> SyncPolicyQueue';
                        log.mm_Message__c = 'ErrorStatusCode  ->'+err.getStatusCode()+'\n\n ErrorMessage  ->'+err.getMessage()+'\n\n Error Fields ->'+err.getFields();
                        errorLogs.add(log);
                    }
                }
            }
        }
        insert errorLogs;
    }
}