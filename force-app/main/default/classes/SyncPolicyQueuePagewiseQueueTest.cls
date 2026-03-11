@IsTest
public class SyncPolicyQueuePagewiseQueueTest {
    public class DummyHttpCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            String dummyJson = '{"Results":[{' +
                '"Id":1,' +
                '"ClientId":122,' +
                '"ClientName":"Test Client",' +
                '"ClientTelephone":"1234567890",' +
                '"ClientEmail":"test@test.com",' +
                '"InsurerId":1001,' +
                '"PolicyNumber":"POL001",' +
                '"IsLatestTransactionPosted":true,' +
                '"EffectiveDate":"2025-01-01",' +
                '"UpdatedWhen":"2025-05-01",' +
                '"FromDate":"2025-01-01",' +
                '"ToDate":"2025-12-31"' +
            '}]}';

            res.setBody(dummyJson);
            return res;
        }
    }

    @IsTest
    static void testPagewiseQueueExecution() {
        Insight_API_Details__c apiDetail = new Insight_API_Details__c(
            Name='Test API',
            Insight_Endpoint__c='https://dummyendpoint.com/',
            Insight_Username__c='user',
            Insight_Password__c='pass',
            Request_Timeout__c=120000
        );
        insert apiDetail;
        Test.setMock(HttpCalloutMock.class, new DummyHttpCallout());
        List<String> payloadList = new List<String>();
        payloadList.add('{"UpdatedWhenFrom":"2025-01-01","UpdatedWhenTo":"2025-12-31","RowsPerPage":1}');
        payloadList.add('{"UpdatedWhenFrom":"2025-01-02","UpdatedWhenTo":"2025-12-31","RowsPerPage":1}');
        String endpoint = 'dummyEndpoint';
        Test.startTest();
        System.enqueueJob(new SyncPolicyQueuePagewiseQueue(endpoint, payloadList[0], payloadList, 0));
        Test.stopTest();

    }
}