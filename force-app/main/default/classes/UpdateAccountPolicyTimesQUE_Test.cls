@IsTest
public class UpdateAccountPolicyTimesQUE_Test {

    @IsTest
    static void testUpdateAccountFlag_success() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Test.startTest();
        UpdateAccountPolicyTimesQUE.UpdateAccountFlag(acc.Id);
        Test.stopTest();
    }

    @IsTest
    static void testUpdateAccountFlag_catchBlock() {
        Id fakeAccountId = '001000000000000AAA';

        Test.startTest();
        UpdateAccountPolicyTimesQUE.UpdateAccountFlag(fakeAccountId);
        Test.stopTest();
    }

    @IsTest
    static void testUpdateAccountFlag_blankId() {
        Test.startTest();
        UpdateAccountPolicyTimesQUE.UpdateAccountFlag(null);
        Test.stopTest();
    }
}