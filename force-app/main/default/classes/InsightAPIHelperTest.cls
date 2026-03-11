@IsTest
public class InsightAPIHelperTest {

    private class SuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');

            if (req.getEndpoint().contains('/Client/Create')) {
                res.setStatusCode(200);
                res.setBody(
                    '{"Client":{"AuditId":123,"CreatedWhen":"2025-01-01","CreatedWho":"Test","StandardIndustryCode":"SIC"}}'
                );
            } 
            else if (req.getEndpoint().contains('/Client/update')) {
                res.setStatusCode(500);
                res.setBody('Update failed');
            } 
            else {
                res.setStatusCode(200);
                res.setBody(
                    '{"Client":{"StandardIndustryCode":"SIC","StandardIndustryCodeName":"Name"}}'
                );
            }
            return res;
        }
    }

    private class ErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');

            if (req.getEndpoint().contains('/Client/Create')) {
                res.setStatusCode(200);
                res.setBody('{"Client":{"AuditId":"INVALID"}}');
            } else {
                res.setStatusCode(400);
                res.setBody('Bad Request');
            }
            return res;
        }
    }

    private static void insertCustomSetting() {
        insert new Insight_API_Details__c(
            Name = 'Test',
            Insight_Endpoint__c = 'https://test.com',
            Insight_Username__c = 'user',
            Insight_Password__c = 'pass',
            Request_Timeout__c = 20000
        );
    }

    @IsTest
    static void test_sendClientDetails_create_success() {
        insertCustomSetting();

        Account acc = new Account(
            Name = 'Create Acc',
            BillingStreet = 'Line1\nLine2\nLine3',
            BillingCity = 'City',
            BillingState = 'State',
            BillingPostalCode = '12345',
            BillingCountry = 'Country',
            Phone = '12345678901234567',
            Fax = '12345678901234567'
        );
        insert acc;

        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        Test.startTest();
        InsightAPIHelper.sendClientDetails(acc, 'create', '1', 1);
        Test.stopTest();
    }

    @IsTest
    static void test_sendClientDetails_create_catchBlock() {
        insertCustomSetting();

        Account acc = new Account(Name = 'Catch Acc');
        insert acc;

        Test.setMock(HttpCalloutMock.class, new ErrorMock());

        Test.startTest();
        InsightAPIHelper.sendClientDetails(acc, 'create', '1', 1);
        Test.stopTest();
    }

    @IsTest
    static void test_sendClientDetails_update_non200() {
        insertCustomSetting();

        Account acc = new Account(
            Name = 'Update Acc',
            mm_INSIGHTS_Id__c = '123'
        );
        insert acc;

        Test.setMock(HttpCalloutMock.class, new ErrorMock());

        Test.startTest();
        InsightAPIHelper.sendClientDetails(acc, 'update', '1', 1);
        Test.stopTest();
    }

    @IsTest
    static void test_sendClientDetails_nullAccount() {
        Test.startTest();
        InsightAPIHelper.sendClientDetails(null, 'create', '1', 1);
        Test.stopTest();
    }

    @IsTest
    static void test_getClientDetails_skippedInTest() {
        Test.startTest();
        InsightAPIHelper.getClientDetails('123', '001000000000000AAA');
        Test.stopTest();
    }

    @IsTest
    static void test_updateClientDetailsOnInsight_fullPath() {
        insertCustomSetting();

        Account acc = new Account(
            Name = 'Update Client',
            BillingStreet = 'Street1\nStreet2',
            BillingCity = 'City',
            BillingState = 'State',
            BillingPostalCode = '12345',
            BillingCountry = 'Country',
            Phone = '1234567890',
            Fax = '1234567890'
        );
        insert acc;

        String insightJson =
            '{"Client":{"StandardIndustryCode":"SIC","StandardIndustryCodeName":"Name"}}';

        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        Test.startTest();
        InsightAPIHelper.updateClientDetailsOnInsight(insightJson, acc.Id);
        Test.stopTest();
    }

    @IsTest
    static void test_updateClientDetailsOnInsight_earlyReturn() {
        Test.startTest();
        InsightAPIHelper.updateClientDetailsOnInsight(null, null);
        Test.stopTest();
    }
}