@isTest
private class SCHBatchActivePolicy_dynamicMin_Test {

    @isTest
    static void testScheduledBatchExecution() {
        
        Integer minutes = 30; // test value

        Test.startTest();

        String cronExp = '0 0 0 1 1 ? 2050';  
        System.schedule('Test_SCH_Active_Policy', cronExp, new SCHBatchActivePolicy_dynamicMin(minutes));

        Test.stopTest(); 
    }
}