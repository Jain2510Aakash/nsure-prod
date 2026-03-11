/*****
* Created by Aakash Jain[31-10-2025]
* Test Class: SCHActivePolicy_Test
* Description: This scheduler runs every day 10:00 AM
* Referenced From : Scheduled
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================

For Abort 

List<CronTrigger> jobsToAbort = [SELECT Id, CronJobDetail.Name FROM CronTrigger WHERE CronJobDetail.Name LIKE 'SCHActivePolicy%'];
for (CronTrigger job : jobsToAbort) {
System.abortJob(job.Id);
System.debug('Aborted job: ' + job.CronJobDetail.Name);
}

For Schedule
String cronExp = '0 0 10 * * ?';  // Run every day at 10:00 AM
System.schedule('SCHActivePolicy - 10 AM', cronExp, new SCHActivePolicy());

*/
public class SCHActivePolicy implements Schedulable {
    
    public void execute(SchedulableContext sc) {
        database.executebatch(new BatchActivePolicy(),200);   
    }
}