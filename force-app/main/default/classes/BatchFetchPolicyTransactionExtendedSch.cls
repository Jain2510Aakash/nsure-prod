/*****
* Created by Sunil[10-06-2025]
* Test Class: 
* Description: This scheduler runs at 10:00 PM every day to fetch the Policy Transaction Extended for posted and invoice related details from Insight
* Referenced From : Scheduled
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================

Abort 

List<CronTrigger> jobsToAbort = [SELECT Id, CronJobDetail.Name FROM CronTrigger WHERE CronJobDetail.Name LIKE 'BatchFetchPolicyTransactionExtendedSch_10%'];
for (CronTrigger job : jobsToAbort) {
System.abortJob(job.Id);
System.debug('Aborted job: ' + job.CronJobDetail.Name);
}

Schedule

String cronExp = '0 0 22 * * ?'; // every day 10:00 PM
String jobName = 'BatchFetchPolicyTransactionExtendedSch_10:00PM';
System.schedule(jobName, cronExp, new BatchFetchPolicyTransactionExtendedSch());

*/
global class BatchFetchPolicyTransactionExtendedSch implements Schedulable {
    
    global void execute(SchedulableContext sc) {
        
        Database.executeBatch(new BatchFetchPolicyTransactionExtended(),1);
    }
}