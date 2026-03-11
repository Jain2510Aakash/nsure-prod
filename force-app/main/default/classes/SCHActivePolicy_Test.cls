@isTest
private class SCHActivePolicy_Test {
    
    
    @isTest
    static void testScheduledBatchExecution() {
        String cronExp = '0 0 10 * * ?';  // Run every day at 10:00 AM
        System.schedule('SCHActivePolicy - 10 AM', cronExp, new SCHActivePolicy());
    }
}