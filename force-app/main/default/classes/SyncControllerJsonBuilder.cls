/*****
* Created by Aakash Jain[04-12-2025]
* Test Class: SyncControllerJsonBuilderTest(100%)
* Description: 
* Referenced From : 
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
* Aakash Jain		17-12-25		Changed updated date to created date
****************************************************/
public class SyncControllerJsonBuilder {
    
    public static String generatePolicyJson(DateTime fromDate, DateTime toDate, integer RowsPerPage){
        Map<String, Object> policy = new Map<String, Object>();
        // hardcoded value for year to get some response
        string createdFrom = fromDate.format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        string createdTo = toDate.format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        
        policy.put('createdWhenTo', createdTo); 
        policy.put('createdWhenFrom', createdFrom); 
        policy.put('RowsPerPage', RowsPerPage); 
        
        system.debug('policy->'+policy);
        
        return JSON.serialize(policy);
    }
    
    public static String generatePolicyJsonPageNumberwise(string fromDate, string toDate, integer RowsPerPage, integer PageNumber){
        Map<String, Object> policy = new Map<String, Object>();
        // hardcoded value for year to get some response
        //string UpdatedWhenFrom = fromDate.format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        //string UpdatedWhenTo = toDate.format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        
        policy.put('CreatedWhenTo', toDate); 
        policy.put('createdWhenFrom', fromDate); 
        policy.put('createdPage', RowsPerPage); 
        policy.put('PageNumber', PageNumber); 

        system.debug('policy->'+policy);
        
        return JSON.serialize(policy);
    }
    public static String generatePolicyTransactionJson(){
        Map<String, Object> policy = new Map<String, Object>();
        // hardcoded value for year to get some response
        string createdWhenFrom = (System.now().addMinutes(-10)).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        string createdWhenTo = (System.now()).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        
        policy.put('createdWhenTo', createdWhenTo); 
        policy.put('createdWhenFrom', createdWhenFrom); 
        policy.put('RowsPerPage', 100); 
        
        system.debug('policy->'+policy);
        
        return JSON.serialize(policy);
    }
    public static String generatePolicyParticipantJson(){
        Map<String, Object> policy = new Map<String, Object>();
        // hardcoded value for year to get some response
        string createdWhenFrom = (System.now().addMinutes(-10)).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        string createdWhenTo = (System.now()).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        
        policy.put('createdWhenTo', createdWhenTo); 
        policy.put('createdWhenFrom', createdWhenFrom); 
        policy.put('RowsPerPage', 100); 
        
        system.debug('policy->'+policy);
        
        return JSON.serialize(policy);
    }
}