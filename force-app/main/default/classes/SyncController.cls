/*****
* Created by Aakash Jain[03-12-2025]
* Test Class: SyncControllerTest(90%)
* Description: 
* Referenced From : Aura component which is exposed as a Tab <-> Sync Data From Insight
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
* Aakash Jain		17-12-25		Changed updated date to created date

****************************************************/

public class SyncController {
    public static string endpointPath = '';
    public static integer RowsPerPage = 50;
    public static integer PageNumber = 1;
    public static integer daysInterval = 29;

    @AuraEnabled
    public static void syncRecords(DateTime createdFrom, DateTime createdTo, String objectName) {
        // Your logic to call Queueable / Batch etc.
        System.debug('Received From LWC: \n Created Date From ->' + createdFrom + '\n Created Date To ->' + createdTo + '\n Object Name ->' + objectName);
        List<String> jsonBodyToGetPolicy = new List<String>();

        endpointPath = '/'+objectName+'/List';
        system.debug('endpointPath->'+endpointPath);
        
        List<Map<String, Date>> result = SyncController.splitInto30DayIntervals(createdFrom, createdTo);        
        system.debug('result->'+result);
        system.debug('result.size()->'+result.size());
        
        //max should be less then 49 if not set max as 49
        integer max = result.size();
        
        if(max > 49){
            max = 49;
        }
        
        if(!result.isEmpty()){
            for(integer i = 0; i < max ; i++){
                //Map<String, Date> singleRec : result){
                system.debug(result[i].get('from'));
                system.debug(result[i].get('to'));
                string jsonBody = SyncControllerJsonBuilder.generatePolicyJson(result[i].get('from'), result[i].get('to'), RowsPerPage);
                jsonBodyToGetPolicy.add(jsonBody);
            }
            system.debug('jsonBodyToGetPolicy->'+jsonBodyToGetPolicy);

            if(!jsonBodyToGetPolicy.isEmpty() && !Test.isRunningTest() && objectName =='Policy'){
                for(String jsonBodyRec : jsonBodyToGetPolicy){
                    System.enqueueJob(new SyncPolicyQueue(endpointPath,jsonBodyRec));
                }
            }else if(!jsonBodyToGetPolicy.isEmpty() && !Test.isRunningTest() && objectName =='PolicyTransaction'){
                for(String jsonBodyRec : jsonBodyToGetPolicy){
                    System.enqueueJob(new SyncPolicyTransactionQueue(endpointPath,jsonBodyRec));
                }
            } else if(!jsonBodyToGetPolicy.isEmpty() && !Test.isRunningTest() && objectName =='MultiClient'){
                Database.executeBatch(new SyncPolicyTransPartBCH(createdFrom, createdTo), 1);
            }
        }
    }
    
    public static List<Map<String, Date>> splitInto30DayIntervals(DateTime startDate, DateTime endDate) {
        List<Map<String, Date>> intervals = new List<Map<String, Date>>();
        Date currentStart = Date.valueOf(startDate);
        
        while (currentStart <= endDate) {
            Date currentEnd = currentStart.addDays(daysInterval);
            
            if (currentEnd > endDate) {
                currentEnd = Date.valueOf(endDate);
            }
            intervals.add(new Map<String, Date>{
                'from' => currentStart,
                    'to'   => currentEnd
                    });
            
            currentStart = currentEnd.addDays(1);
        }
        return intervals;
    }
}