@IsTest
public class SyncPolicyTransactionQueueTest {
    private class MockResp implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            String body =
            '{' +
                '"PageCount":1,' +
                '"Results":[' +
                    '{' +
                        '"Id":5011,' +
                        '"PolicyId":1001,' +
                        '"TransactionNumber":"TX-09",' +
                        '"TransactionTypeName":"New",' +
                        '"EffectiveDate":"2024-05-01",' +
                        '"expirationDate":"2024-12-31",' +
                        '"InvoiceNumber":"INV-99",' +
                        '"BasePremium":500,' +
                        '"TotalBasePremium":500,' +
                        '"HasMultiClient":false,' +
                        '"accountId":"A1",' +
                        '"Name":"TX-09"' +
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
    static void testQueueExecution() {
        Insight_API_Details__c api = new Insight_API_Details__c(
            Name='A',
            Insight_Endpoint__c='https://t.com/',
            Insight_Username__c='u',
            Insight_Password__c='p',
            Request_Timeout__c=1000
        );
        insert api;
        Account acc = new Account(Name='Insured');
        insert acc;

        InsurancePolicy pol = new InsurancePolicy(
            Name='P1',
            mm_External_Id__c='1001',
            NameInsuredId = acc.Id
        );
        insert pol;
        String payload = '{"UpdatedWhenFrom":"2024-01-01","UpdatedWhenTo":"2024-12-31","RowsPerPage":100}';
        Test.setMock(HttpCalloutMock.class, new MockResp());
        Test.startTest();
        System.enqueueJob(new SyncPolicyTransactionQueue('/PolicyTransaction/List', payload));
        Test.stopTest();
        List<InsurancePolicyTransaction> txns = [
            SELECT Id, mm_Insight_Record_ID__c, TransactionNumber, InsurancePolicyId
            FROM InsurancePolicyTransaction
        ];
    }
}