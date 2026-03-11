@IsTest
public class SyncControllerJsonBuilderTest {
    @IsTest
    static void testGeneratePolicyJson() {
        DateTime fromDate = DateTime.now().addDays(-1);
        DateTime toDate   = DateTime.now();
        Integer rows = 50;
        String result = SyncControllerJsonBuilder.generatePolicyJson(fromDate, toDate, rows);
        System.assertNotEquals(null, result, 'JSON should not be null');
        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(result);
    }

    @IsTest
    static void testGeneratePolicyJsonPageNumberwise() {
        String fromDate = '2024-10-01T00:00:00Z';
        String toDate = '2024-10-05T00:00:00Z';
        Integer rows = 100;
        Integer page = 3;

        String result = SyncControllerJsonBuilder.generatePolicyJsonPageNumberwise(
            fromDate, toDate, rows, page
        );

        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(result);
    }

    @IsTest
    static void testGeneratePolicyTransactionJson() {
        String result = SyncControllerJsonBuilder.generatePolicyTransactionJson();
        System.assertNotEquals(null, result);
        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(result);
    }

    @IsTest
    static void testGeneratePolicyParticipantJson() {
        String result = SyncControllerJsonBuilder.generatePolicyParticipantJson();
        System.assertNotEquals(null, result);
        Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(result);
    }
}