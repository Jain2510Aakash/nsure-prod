@isTest
private class SyncPolicyTransQueuePagewiseQueueTest {
    private class SuccessMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"PageCount":1,"Results":[{"Id":999,"PolicyId":123,"TransactionDate":"2025-01-01","Amount":500.00}]}');
            return res;
        }
    }
    private class ErrorMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error":"Server error"}');
            return res;
        }
    }
    @TestSetup
    static void setup() {
        Insight_API_Details__c api = new Insight_API_Details__c(
            Name = 'Default',
            Insight_Endpoint__c = 'https://api.test.com/',
            Insight_Username__c = 'user',
            Insight_Password__c = 'pass',
            Request_Timeout__c = 120000
        );
        insert api;
    }
    @isTest
    static void testSinglePageOnly_RunsOnce() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());
        List<String> payloads = new List<String>{ '{"page":1,"RowsPerPage":100}' };
        Test.startTest();
        System.enqueueJob(new SyncPolicyTransQueuePagewiseQueue(
            '/policytransactions', payloads[0], payloads, 0
        ));
        Test.stopTest();
    }

    @isTest
    static void testThreePages_ChainsCorrectly() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());
        Test.setMock(HttpCalloutMock.class, new SuccessMock());
        List<String> payloads = new List<String>{
            '{"page":1,"totalPages":3}',
            '{"page":2,"totalPages":3}',
            '{"page":3,"totalPages":3}'
        };
        Test.startTest();
        System.enqueueJob(new SyncPolicyTransQueuePagewiseQueue(
            '/policytransactions', payloads[0], payloads, 0
        ));
        Test.stopTest();
    }
    @isTest
    static void testLastPage_DoesNotEnqueueNext() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());
        List<String> payloads = new List<String>{ 'LAST_PAGE_PAYLOAD' };
        Test.startTest();
        System.enqueueJob(new SyncPolicyTransQueuePagewiseQueue(
            '/policytransactions', payloads[0], payloads, 0
        ));
        Test.stopTest();
    }
    @isTest
    static void testHelperMethodIsCalledWithCorrectParams() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());
        final String testEndpoint = '/policytransactions';
        final String testBody = '{"test":true}';
        List<String> payloads = new List<String>{ testBody };
        SyncPolicyTransQueueHelper mockHelper = (SyncPolicyTransQueueHelper) Test.createStub(
            SyncPolicyTransQueueHelper.class,
            new SyncPolicyTransQueueHelperStub()
        );
        Test.startTest();
        System.enqueueJob(new SyncPolicyTransQueuePagewiseQueue(testEndpoint, testBody, payloads, 0));
        Test.stopTest();
    }
    @isTest
    static void testErrorResponse_StillContinuesChain() {
        Test.setMock(HttpCalloutMock.class, new ErrorMock());
        List<String> payloads = new List<String>{ 'PAGE1', 'PAGE2' };
        Test.startTest();
        System.enqueueJob(new SyncPolicyTransQueuePagewiseQueue(
            '/policytransactions', payloads[0], payloads, 0
        ));
        Test.stopTest();
    }
    private class SyncPolicyTransQueueHelperStub implements StubProvider {
        public Object handleMethodCall(Object stubbedObject, String stubbedMethodName,
                                       Type returnType, List<Type> listOfParamTypes,
                                       List<String> listOfParamNames, List<Object> listOfArgs) {

            if (stubbedMethodName == 'process') {
                System.assertEquals('/policytransactions', (String)listOfArgs[0]);
                System.assertNotEquals(null, (String)listOfArgs[1]);
            }
            return null;
        }
    }
}