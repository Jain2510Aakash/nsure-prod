public class PolicyJsonBuilder {
    public static string UpdatedWhenFrom = (datetime.newInstance(2025, 1, 1)).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
    
    public static String generateCreatedPolicyJson() {
        Map<String, Object> policy = new Map<String, Object>();
        // hardcoded value for year to get some response
        string CreatedWhenFrom = (System.now().addMinutes(-10)).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        string CreatedWhenTo = (System.now()).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        
        policy.put('CreatedWhenTo', CreatedWhenTo); 
        policy.put('CreatedWhenFrom', CreatedWhenFrom); 
        policy.put('RowsPerPage', 100); 
        
        system.debug('policy->'+policy);
        
        return JSON.serialize(policy);
    }
    public static String generateUpdatedPolicyJson() {
        Map<String, Object> policy = new Map<String, Object>();
        // hardcoded value for year to get some response
        string UpdatedWhenFrom = (System.now().addMinutes(-10)).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        string UpdatedWhenTo = (System.now()).format('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'', 'UTC');
        
        policy.put('UpdatedWhenTo', UpdatedWhenTo); 
        policy.put('UpdatedWhenFrom', UpdatedWhenFrom); 
        policy.put('RowsPerPage', 100); 
        system.debug('policy->'+policy);
        
        return JSON.serialize(policy);
    }
    public static String generateGetPolicyListJson(string clientId) {
        //consider only getting policy created from 1-Jan elliott has mentioned this
        
        
        Map<String, Object> requestBody = new Map<String, Object>();
        System.debug('requestBody=== '+ requestBody);
        requestBody.put('ClientId', clientId); 
        requestBody.put('RowsPerPage', 100); 
        requestBody.put('UpdatedWhenFrom', PolicyJsonBuilder.UpdatedWhenFrom); 
        
        system.debug('requestBody->'+requestBody);
        return JSON.serialize(requestBody);
    }
}