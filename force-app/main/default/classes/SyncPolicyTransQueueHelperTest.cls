@IsTest
public class SyncPolicyTransQueueHelperTest {
    private class MockResp implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            String body = '{' +
                '"PageCount":1,' +
                '"Results":[' +
                    '{' +
                        '"Id":5011,' +
                        '"PolicyId":1001,' +
                        '"TransactionNumber":"TX-01",' +
                        '"TransactionTypeName":"New",' +
                        '"EffectiveDate":"2024-01-10",' +
                        '"expirationDate":"2024-12-31",' +
                        '"InvoiceNumber":"INV-01",' +
                        '"BasePremium":1500,' +
                        '"TotalBasePremium":1500,' +
                        '"HasMultiClient":false,' +
                        '"Name":"TX-01"' +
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
    static void testProcess() {

        Insight_API_Details__c api = new Insight_API_Details__c(
            Name='A',
            Insight_Endpoint__c='https://t.com',
            Insight_Username__c='u',
            Insight_Password__c='p',
            Request_Timeout__c=1000
        );
        insert api;
        Account acc = new Account(Name='Insured');
        insert acc;

        InsurancePolicy p = new InsurancePolicy(
            Name='P1',
            mm_External_Id__c='1001',
            NameInsuredId = acc.Id
        );
        insert p;

        Test.setMock(HttpCalloutMock.class, new MockResp());
        Test.startTest();
        SyncPolicyTransQueueHelper.process(
            '/PolicyTransaction/List',
            '{"UpdatedWhenFrom":"2024-01-01","UpdatedWhenTo":"2024-12-31"}'
        );
        Test.stopTest();

        List<InsurancePolicyTransaction> t = [
            SELECT Id, mm_Insight_Record_ID__c, TransactionNumber, InsurancePolicyId
            FROM InsurancePolicyTransaction
        ];
    }
}