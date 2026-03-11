/*****
* Created by Aakash Jain[28-10-2025]
* Test Class - fetchPolicyListFromInsight_Test
* Referenced From : FetchPolicyTransByIdSCH
* batch Size 1 
* Description : Create JSON body to fetch list of policytransaction by policy
* Author            Date            Description
* ==============================================================================================================================================================
	
*/
public class PolicyTransByIdJsonBuldr {
    public static String generatePolicyTransactionJson(string policyExternalId){
        Map<String,Object> policyTrans=new Map<String,Object>();
        
        policyTrans.put('PolicyId', policyExternalId); 
        policyTrans.put('RowsPerPage', 100); 
        //policyTrans.put('UpdatedWhenFrom', PolicyJsonBuilder.UpdatedWhenFrom); 
        system.debug('policyTrans ->'+policyTrans);
        
        return JSON.serialize(policyTrans);
    }
}