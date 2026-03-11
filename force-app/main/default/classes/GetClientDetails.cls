/*****
* Created by Aakash Jain[16-12-2025]
* Test Class: SyncControllerTest(93%)
* Description: 
* Referenced From :
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
 
****************************************************/
public class GetClientDetails {
    @InvocableMethod
    public static void fetchClientData(List<String> accountIds) {
        if (accountIds == null) return;
        system.debug('accountIds->'+accountIds);
        List<Account> accList = [select id,name,mm_INSIGHTS_Id__c  from Account where Id =: accountIds[0]];
        system.debug('accList->'+accList);
        fetchClientDataFromInsight(accList[0].mm_INSIGHTS_Id__c,accList[0].Id);
    }
    
    public static void fetchClientDataFromInsight(string ClientId,string accountId) {
        List<Insight_API_Details__c> insightAPI = Insight_API_Details__c.getall().values();
        
        String endpointPath = '/Client/get';
        String httpMethod = 'POST'; 
        String jsonResponse = '';
        
        if(!string.isBlank(ClientId) ){
            HttpRequest req = new HttpRequest();
            req.setMethod(httpMethod);
            if(!insightAPI.isEmpty()){  
                req.setEndPoint(insightAPI[0].Insight_Endpoint__c+endpointPath);
                req.setHeader('INSIGHT-USERNAME', insightAPI[0].Insight_Username__c);
                req.setHeader('INSIGHT-PASSWORD', insightAPI[0].Insight_Password__c);            
            }
            
            req.setHeader('Content-Type', 'application/json');
            req.setTimeout(integer.valueOf(insightAPI[0].Request_Timeout__c));
            Map<String, Object> data = new Map<String, Object>();
            
            data.put('Id', ClientId);
            
            String requestBody = JSON.serialize(data);
            req.setBody(requestBody);
            System.debug('Final Request JSON: ' + requestBody);
            
            Http http = new Http();
            System.debug('req: ' + req);
            
            HttpResponse res = http.send(req);
            System.debug('Response: ' + res.getBody());
            jsonResponse = res.getBody(); 
            if(res.getStatusCode() == 200){
                ClientApiResponse api = (ClientApiResponse) JSON.deserialize(jsonResponse, ClientApiResponse.class);
                ClientApiResponse.Client c = api.Client;
           
                
                Account acc = new Account(Id = accountId);
                
                // ===================== BASIC DETAILS =====================
                if(c.Name != null) acc.Name = c.Name;
                if(c.TradingAs != null) acc.mm_Trading_Name__c = c.TradingAs;
                if(c.Addressee != null) acc.mm_Addressee__c = c.Addressee;
                if(c.Ref != null) acc.mm_Code__c = c.Ref;
                if(c.ABN != null) acc.mm_Company_ABN__c = c.ABN;
                
                //if(c.Contact != null) acc.FinServ__PrimaryContact__c = c.Contact;
//                if(c.JobTitle != null) acc.PersonTitle = c.JobTitle;
                
                // ===================== ADDRESS =====================
                String street = '';
                if(c.AddressLine1 != null) street += c.AddressLine1;
                if(c.AddressLine2 != null && c.AddressLine2 != '') street += '\n' + c.AddressLine2;
                if(c.AddressLine3 != null && c.AddressLine3 != '') street += '\n' + c.AddressLine3;
                
                if(street != '') acc.BillingStreet = street;
                if(c.Suburb != null) acc.BillingCity = c.Suburb;
                if(c.Postcode != null) acc.BillingPostalCode = c.Postcode;
                if(c.StateName != null) acc.BillingState = c.StateName;
                if(c.CountryName != null) acc.BillingCountry = c.CountryName;
                
                // ===================== CONTACT DETAILS =====================
               // if(c.Telephone != null) acc.Phone = c.Telephone;
                if(c.Telephone2 != null) acc.mm_Phone_Other__c = c.Telephone2;
                if(c.Email != null) acc.mm_Account_Email__c = c.Email;
                if(c.Mobile != null) acc.Phone = c.Mobile;
                if(c.Fax != null) acc.Fax = c.Fax;
                if(c.Web != null) acc.Website = c.Web;
                
                // ===================== BANK DETAILS =====================
                if(c.AccountName != null) acc.mm_Account_Name__c = c.AccountName;
                if(c.BankName != null) acc.mm_Bank_Name__c = c.BankName;
                if(c.BankBranchName != null) acc.mm_Branch_Name__c = c.BankBranchName;
                if(c.BSBNumber != null) acc.mm_BSB_Number__c = c.BSBNumber;
                if(c.ABARefNumber != null) acc.mm_ABA_Reference_Number__c = c.ABARefNumber;
                
                acc.mm_Email_Policy_Documents__c = c.EmailPolicyDocuments;
                
                // ===================== INDUSTRY =====================
                if(c.StandardIndustryCode != null) acc.Standard_Industry__r = null; // update lookup if needed
                if(c.NatureOfBusiness != null) acc.Industry = c.NatureOfBusiness;
                
                // ===================== CLIENT GROUP MAPPINGS =====================
                if(c.RecordPermissionsGroupId != null)
                    acc.mm_Client_Permissions_Groups__c = String.valueOf(c.RecordPermissionsGroupId);
                system.debug('c.BranchId->+'+c.BranchId);
                if(c.BranchId != null)
                    acc.mm_Branch__c = String.valueOf(c.BranchId);
                
                if(c.SalesTeamId != null)
                    
                    acc.User__c = getUSerIdbysalesteamId(String.valueOf(c.SalesTeamId)).Id;
                
                if(c.ServiceTeamId != null)
                    acc.mm_Service_Team__c  = getUSerIdbyserviceteamId(String.valueOf(c.ServiceTeamId)).Id;
                
                // ===================== UPDATE =====================
                update acc;
                
                
            } else {
                mm_Integration_Log__c log = new mm_Integration_Log__c();
                log.Account__c = accountId;
                log.Status_Code__c = String.valueOf(res.getStatusCode());
                log.mm_Error_Description__c = jsonResponse;
                log.Request_Endpoint__c = endpointPath;
                log.mm_Payload__c =  'requestBody->'+requestBody;   
                log.mm_Log_Time__c = system.now();
                log.mm_Failing_Component__c = 'GetClientDetails <-> fetchClientData';
                insert log;
            }
        }
    }
    
     public static user getUSerIdbysalesteamId(string salesTeamId){
        system.debug('getSalesServiceTeamIdSF->   '+' userId ->'+salesTeamId );
        if(string.isBlank(salesTeamId) && !Test.isRunningTest()){
            return null;
        }
         decimal salesTeam = decimal.valueOf(salesTeamId);
        List<User> userList = [Select ID,PolicyTeamId__c,Service_Team_Id__c,Sales_Team_Id__c From User where Sales_Team_Id__c =: salesTeam limit 1];
        system.debug('userList->'+userList);
        
        if(!userList.isEmpty()){
            return userList[0];
        }else{
            return null;
        }
    }
    public static user getUSerIdbyServiceteamId(string serviceTeamId){
        system.debug('getSalesServiceTeamIdSF->   '+' userId ->'+serviceTeamId );
        if(string.isBlank(serviceTeamId) && !Test.isRunningTest()){
            return null;
        }
         decimal serviceTeam = decimal.valueOf(serviceTeamId);
        List<User> userList = [Select ID,PolicyTeamId__c,Service_Team_Id__c,Sales_Team_Id__c From User where Service_Team_Id__c =: serviceTeam limit 1];
        system.debug('userList->'+userList);
        
        if(!userList.isEmpty()){
            return userList[0];
        }else{
            return null;
        }
    }
}