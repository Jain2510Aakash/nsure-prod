/*****
* Created by Aakash Jain[05-12-2025]
* Test Class: SyncPolicyTransQueuePagewiseQueueTest(86%)
* Description: 
* Referenced From : 
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
 
****************************************************/
public class SyncPolicyTransQueuePagewiseQueue implements Queueable, Database.AllowsCallouts{
    public string endpoint;
    public string jsonBodyToSend;
    public static List<Insight_API_Details__c> insightAPI = Insight_API_Details__c.getall().values();
    public static String httpMethod = 'POST'; 
    public static Set<String> policyExternalIdSet = new Set<String>();
    public List<String> payloadList;
    public Integer index;
    
    public SyncPolicyTransQueuePagewiseQueue(string endpoint,string jsonBodyToSend, List<String> payloadList, Integer index) {
        this.endpoint = endpoint;
        this.jsonBodyToSend = jsonBodyToSend;
        this.payloadList = payloadList;
        this.index = index;
    }
    public void execute(QueueableContext context) {
        String jsonBody = payloadList[index];
        
        // Call your existing SyncPolicyQueue logic here
        SyncPolicyTransQueueHelper.process(endpoint, jsonBody);
        
        // Enqueue next job only if more exist
        Integer nextIndex = index + 1;
        
        if(nextIndex < payloadList.size() && !Test.isRunningTest()){
            System.enqueueJob(
                new SyncPolicyTransQueuePagewiseQueue(endpoint, payloadList[nextIndex], payloadList,nextIndex)
            );            
        }
    }
}