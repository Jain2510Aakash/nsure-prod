@IsTest
public class SCHBatchPremiumFieldsCalc_Test {

    @IsTest
    static void testSchedulableExecution() {

        String cronExp = '0 0 0 1 1 ? 2099';

        Test.startTest();

        // Schedule the job
        System.schedule(
            'Test SCHBatchPremiumFieldsCalc',
            cronExp,
            new SCHBatchPremiumFieldsCalc()
        );

        Test.stopTest();

    }
}