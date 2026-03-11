@IsTest
public class SyncPolicyTransPartBCHTest {

    private class MockMultiClientResp implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {

            String body =
            '{' +
                '"Clients":[' +
                    '{' +
                        '"Id":9001,' +
                        '"ClientId":"AC1001",' +
                        '"ClientName":"Test Client A",' +
                        '"ParentId":"5011"' +
                    '}' +
                ']' +
            '}';

            HttpResponse r = new HttpResponse();
            r.setStatusCode(200);
            r.setBody(body);
            return r;
        }
    }

    @IsTest
    static void testBatchExecution() {

        Insight_API_Details__c api = new Insight_API_Details__c(
            Name='API',
            Insight_Endpoint__c='https://test.com',
            Insight_Username__c='u',
            Insight_Password__c='p',
            Request_Timeout__c=1000
        );
        insert api;

        Account acc = new Account(
            Name='Insured',
            mm_INSIGHTS_Id__c='AC1001'
        );
        insert acc;

        InsurancePolicy pol = new InsurancePolicy(
            Name='Policy1',
            mm_External_Id__c='POL-101',
            NameInsuredId=acc.Id
        );
        insert pol;

        InsurancePolicyTransaction ipt = new InsurancePolicyTransaction(
            Name='T1',
            mm_Insight_Record_ID__c='5011',
            InsurancePolicyId=pol.Id
        );
        insert ipt;

        Test.setMock(HttpCalloutMock.class, new MockMultiClientResp());

        Test.startTest();
        SyncPolicyTransPartBCH b =
            new SyncPolicyTransPartBCH(
                DateTime.now().addDays(-1),
                DateTime.now().addDays(1)
            );
        Database.executeBatch(b, 50);
        Test.stopTest();

        List<InsurancePolicyParticipant> participants = [
            SELECT Id, IPP_Insight_Id__c, ParticipantName, PrimaryParticipantAccountId
            FROM InsurancePolicyParticipant
        ];

        System.assertEquals(1, participants.size());
        System.assertEquals('9001', participants[0].IPP_Insight_Id__c);
        System.assertEquals('Test Client A', participants[0].ParticipantName);
        System.assertEquals(acc.Id, participants[0].PrimaryParticipantAccountId);
    }
}