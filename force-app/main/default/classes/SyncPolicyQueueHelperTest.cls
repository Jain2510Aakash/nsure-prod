@IsTest
private class SyncPolicyQueueHelperTest {
 
    // --- Mock for HTTP Callout ---
    private class PolicyMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            String jsonResponse = '{' +
                '"Results": [' +
                '{' +
                '"Id": 12312312,' +
                '"ClientId": 12341,' +
                '"ClientName": "John Doe",' +
                '"ClientTelephone": "9876543210",' +
                '"ClientEmail": "john@example.com",' +
                '"InsurerId": 1,' +
                '"PolicyNumber": "P-12345",' +
                '"Balance": 200.50,' +
                '"Description": "Motor Policy",' +
                '"TypeDescription": "Comprehensive",' +
                '"EffectiveDate": "2024-01-01",' +
                '"FromDate": "2024-01-01",' +
                '"ToDate": "2025-01-01",' +
                '"Insured": "John",' +
                '"NumTransactions": 3,' +
                '"IsInstalmentPolicy": true,' +
                '"Period": 1,' +
                '"HasCoinsurance": false,' +
                '"HasMultiClient": false,' +
                '"StandardIndustryCode": "SIC001",' +
                '"ClassOfRisk": "RiskA",' +
                '"ClassOfRiskId": "1",' +
                '"PolicyTeamId": "1",' +
                '"IsLatestTransactionPosted": true' +
                '},' +
                '{' +
                '"Id": 432,' +
                '"ClientId": 876,' +
                '"ClientName": "John Doe",' +
                '"ClientTelephone": "9876543210",' +
                '"ClientEmail": "john@example.com",' +
                '"InsurerId": 1,' +
                '"PolicyNumber": "P-12345",' +
                '"Balance": 200.50,' +
                '"Description": "Motor Policy",' +
                '"TypeDescription": "Comprehensive",' +
                '"EffectiveDate": "2024-01-01",' +
                '"FromDate": "2024-01-01",' +
                '"ToDate": "2025-01-01",' +
                '"Insured": "John",' +
                '"NumTransactions": 3,' +
                '"IsInstalmentPolicy": true,' +
                '"Period": 1,' +
                '"HasCoinsurance": false,' +
                '"HasMultiClient": false,' +
                '"StandardIndustryCode": "SIC001",' +
                '"ClassOfRisk": "RiskA",' +
                '"ClassOfRiskId": "1",' +
                '"PolicyTeamId": "1",' +
                '"IsLatestTransactionPosted": true' +
                '}' +
                '],' +
                '"HasError": false' +
                '}';
 
 
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody(jsonResponse);
            return res;
        }
    }
    private class PolicyMockV1 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
 
            String jsonResponse = '{' +
                '"Results": [' +
                '  {' +
                '   "Id": 432,' +
                '   "ClientId": 876,' +
                '   "ClientName": "John Doe",' +
                '   "ClientTelephone": "9876543210",' +
                '   "ClientEmail": "john@example.com",' +
                '   "InsurerId": 1,' +
                '   "PolicyNumber": "P-12345",' +
                '   "Balance": 200.50,' +
                '   "Description": "Motor Policy",' +
                '   "TypeDescription": "Comprehensive",' +
                '   "EffectiveDate": "2024-01-01",' +
                '   "FromDate": "2024-01-01",' +
                '   "ToDate": "2025-01-01",' +
                '   "Insured": "John",' +
                '   "NumTransactions": 3,' +
                '   "IsInstalmentPolicy": true,' +
                '   "Period": 1,' +
                '   "HasCoinsurance": false,' +
                '   "HasMultiClient": false,' +
                '   "StandardIndustryCode": "SIC001",' +
                '   "ClassOfRisk": "RiskA",' +
                '   "ClassOfRiskId": "1",' +
                '   "PolicyTeamId": "1",' +
                '   "IsLatestTransactionPosted": true' +
                '  }' +
                '],' +
                '"HasError": false' +
                '}';
 
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody(jsonResponse);
            return res;
        }
    }
 
    @IsTest
    static void testProcess() {
 
        // -------- CREATE INSIGHT CUSTOM SETTING --------
        Insight_API_Details__c api = new Insight_API_Details__c(
            Name = 'TestAPI',
            Insight_Endpoint__c = 'https://example.com/',
            Insight_Username__c = 'user',
            Insight_Password__c = 'pass',
            Request_Timeout__c = 60000
        );
        insert api;
 
        // -------- CREATE ACCOUNT (INSURER SIDE) --------
        Account insurer = new Account(
            Name = 'Insurer A',
            mm_INSIGHTS_Id__c = '12341'
        );
        insert insurer;
 
        // -------- MOCK CALLOUT --------
        Test.setMock(HttpCalloutMock.class, new PolicyMock());
 
        Test.startTest();
        SyncPolicyQueueHelper.process('/policy', '{"test":"yes"}');
        Test.stopTest();
 
    }
     @IsTest
    static void testProcesselse() {
 
        // -------- CREATE INSIGHT CUSTOM SETTING --------
        Insight_API_Details__c api = new Insight_API_Details__c(
            Name = 'TestAPI',
            Insight_Endpoint__c = 'https://example.com/',
            Insight_Username__c = 'user',
            Insight_Password__c = 'pass',
            Request_Timeout__c = 60000
        );
        insert api;
 
        // -------- CREATE ACCOUNT (INSURER SIDE) --------
        Account insurer = new Account(
            Name = 'Insurer A',
            mm_INSIGHTS_Id__c = '94367'
        );
        insert insurer;
 
        // -------- MOCK CALLOUT --------
        Test.setMock(HttpCalloutMock.class, new PolicyMockV1());
 
        Test.startTest();
        SyncPolicyQueueHelper.process('/policy', '{"test":"yes"}');
        Test.stopTest();
 
    }
}