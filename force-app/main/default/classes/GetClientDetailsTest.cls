@isTest
public class GetClientDetailsTest {

    // ----------------------------------------------------------
    // MOCK: Returns the sample JSON structure your code expects
    // ----------------------------------------------------------
    private class ClientApiMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {

            String mockJson = '{'+
                '"Client": {'+
                '"Name": "Test Client",'+
                '"TradingAs": "Trading Co",'+
                '"Addressee": "Mr John",'+
                '"Ref": "C123",'+
                '"ABN": "54 123 456 789",'+
                '"Contact": "John Doe",'+
                '"JobTitle": "Manager",'+
                '"AddressLine1": "Line 1",'+
                '"AddressLine2": "Line 2",'+
                '"AddressLine3": "Line 3",'+
                '"Suburb": "Sydney",'+
                '"Postcode": "2000",'+
                '"StateName": "Victoria",'+
                '"CountryName": "Australia",'+
                '"Telephone": "1234567",'+
                '"Telephone2": "7654321",'+
                '"Email": "test@test.com",'+
                '"Mobile":"999999999",'+
                '"Fax":"111111",'+
                '"Web":"www.test.com",'+
                '"AccountName":"ACC NAME",'+
                '"BankName":"164",'+
                '"BankBranchName":"Branch X",'+
                '"BSBNumber":"063000",'+
                '"ABARefNumber":"ABA123",'+
                '"EmailPolicyDocuments": true,'+
                '"NatureOfBusiness": "IT Services",'+
                //'"RecordPermissionsGroupId": 178,'+
                //'"BranchId": 170,'+
                '"SalesTeamId": 301,'+
                '"ServiceTeamId": 401'+
                '},'+
                '"Compliances": []}';

            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody(mockJson);
            return res;
        }
    }

    // ----------------------------------------------------------
    // Setup Users
    // ----------------------------------------------------------
    private static User createUser(Integer salesTeamId, Integer serviceTeamId) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];

        User u = new User(
            FirstName='Test',
            LastName='User' + salesTeamId,
            Email='test'+salesTeamId+'@test.com',
            Username='test'+salesTeamId+'@test.com',
            Alias='tst' + salesTeamId,
            TimeZoneSidKey='Asia/Kolkata',
            LocaleSidKey='en_US',
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US',
            ProfileId=p.Id,
            Sales_Team_Id__c = salesTeamId,
            Service_Team_Id__c = serviceTeamId,
            PolicyTeamId__c = 999
        );
        insert u;
        return u;
    }

    // ----------------------------------------------------------
    // MAIN TEST: SUCCESS RESPONSE (200)
    // ----------------------------------------------------------
    @isTest
    static void testSuccessGetClientDetails() {

        // Mock Insight API setup record
        Insight_API_Details__c insight = new Insight_API_Details__c(
            Name = 'TEST',
            Insight_Endpoint__c = 'https://example.com',
            Insight_Username__c = 'user',
            Insight_Password__c = 'pass',
            Request_Timeout__c = 120
        );
        insert insight;

        // Create user for SalesTeamId = 301 and ServiceTeamId = 401
        User salesUser = createUser(301, null);
        User serviceUser = createUser(null, 401);

        // Create account
        Account acc = new Account(
            Name = 'Original Name',
            mm_INSIGHTS_Id__c = '123456'
        );
        insert acc;

        // Assign mock
        Test.setMock(HttpCalloutMock.class, new ClientApiMock());

        // Invoke the invocable method
        Test.startTest();
        GetClientDetails.fetchClientData(new List<String>{acc.Id});
        Test.stopTest();

    }

    // ----------------------------------------------------------
    // TEST: NON-200 STATUS LOG INSERT
    // ----------------------------------------------------------
    private class ErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('Internal Error');
            return res;
        }
    }

    @isTest
    static void testErrorResponse() {

        Insight_API_Details__c insight = new Insight_API_Details__c(
            Name = 'TEST',
            Insight_Endpoint__c = 'https://example.com',
            Insight_Username__c = 'user',
            Insight_Password__c = 'pass',
            Request_Timeout__c = 120
        );
        insert insight;

        Account acc = new Account(
            Name = 'Sample',
            mm_INSIGHTS_Id__c = '890'
        );
        insert acc;

        Test.setMock(HttpCalloutMock.class, new ErrorMock());

        Test.startTest();
        GetClientDetails.fetchClientData(new List<String>{acc.Id});
        Test.stopTest();

    }
}