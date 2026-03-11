@IsTest
private class fetchPolicyListFromInsight_Test {

    // Mock class to simulate Insight API response
    private class PolicyListMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
         
            // Build sample mock JSON response
            String jsonResponse = '{"Results":[{"Id":3474387,"CreatedWho":"NSUREAPI","CreatedWhen":"2025-09-15T10:36:00Z","RowVersion":"000000055F659FCA","Description":"Brief Description","ClientId":101,"BranchId":283,"ClassOfRiskId":34,"ClassOfRisk":"Residential Strata Insurance","ComplianceTypeId":1,"InsurerId":101,"TypeId":2,"TypeDescription":"Quotation","StatusId":0,"IsCurrent":true,"PolicyNumber":"4444","EffectiveDate":"2025-09-15","FromDate":"2025-09-15","ToDate":"2026-09-05","Balance":0.0,"NumTransactions":1,"IsInstalmentPolicy":false,"IsInstalmentPayment":false,"Period":0,"IsHidden":false,"AnzsicAutoComplete":"Accounting Firms [1]","AnzsicInactive":false,"SICIsExternal":false,"StandardIndustryCode":"Accounting Firms [1]","CancellationStatusId":0,"HasCoinsurance":false,"HasMultiClient":false,"ClientName":"Girikon test12","ClientTradingAs":"TradingName","ClientRef":"TEST1","ClientTelephone":"32323232","ClientEmail":"rami@nsure.com.au","ClientStatusId":0,"InsurerName":"Allianz Australia Insurance Limited","InsurerTradingAs":"","InsurerRef":"INSURER","InsurerContact":"Faaizah Banu","InsurerTelephone":"","InsurerMobile":"","InsurerEmail":"Faaizah.banu@allianz.com.au","CanEditPolicyRenewalType":false,"IsLatestTransactionPosted":false,"IsLatestTransactionSunrise":false,"IsLatestTransactionSVU":false,"IsLatestTransactionManual":false,"IsScheduledPayment":false,"NoPolicyValidation":false},{"Id":3474390,"CreatedWho":"NSUREAPI","CreatedWhen":"2025-09-15T10:54:00Z","UpdatedWho":"NSUREAPI","UpdatedWhen":"2025-10-13T10:55:00Z","RowVersion":"000000058E96C71D","Description":"Policy DescriptionUpdated....","ClientId":1012391,"BranchId":283,"ClassOfRiskId":34,"ClassOfRisk":"Residential Strata Insurance","ComplianceTypeId":1,"InsurerId":15955,"TypeId":0,"TypeDescription":"Renewable","StatusId":0,"IsCurrent":true,"PolicyNumber":"1506","EffectiveDate":"2025-09-15","FromDate":"2025-09-15","ToDate":"2026-09-15","Insured":"Girikon test12","Balance":3535.0000,"NumTransactions":1,"CurrentPolicy":9163044,"IsInstalmentPolicy":true,"IsInstalmentPayment":false,"InstalmentPaymentCount":0,"InstalmentPaymentDepositCount":0,"InstalmentPaymentIncludeBrokerFeeInDeposit":false,"InstalmentPaymentSpreadAnnualPremiums":false,"InstalmentPaymentSpreadReturnPremiums":false,"Period":0,"IsHidden":false,"AnzsicId":1338,"AnzsicInactive":false,"SICIsExternal":false,"CancellationStatusId":0,"Notes":"","LatestPolicyPeriodId":5789960,"HasCoinsurance":true,"HasMultiClient":true,"ClientName":"Girikon test12","ClientTradingAs":"TradingName","ClientRef":"TEST1","ClientTelephone":"32323232","ClientEmail":"rami@nsure.com.au","ClientStatusId":0,"InsurerName":"Allianz Australia Insurance Limited","InsurerTradingAs":"","InsurerRef":"INSURER","InsurerContact":"Faaizah Banu","InsurerTelephone":"","InsurerMobile":"","InsurerEmail":"Faaizah.banu@allianz.com.au","CanEditPolicyRenewalType":false,"IsLatestTransactionPosted":true,"IsLatestTransactionSunrise":false,"IsLatestTransactionSVU":false,"IsLatestTransactionManual":true,"IsScheduledPayment":false,"NoPolicyValidation":false}],"PageCount":1,"PageNumber":1}';

               

            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(jsonResponse);
            res.setStatusCode(200);
            return res;
        }
    }

    @TestSetup
    static void setupData() {
        // Create custom setting record (mock API details)
        Insight_API_Details__c apiDetails = new Insight_API_Details__c(
            Name = 'Default',
            Insight_Endpoint__c = 'https://mockendpoint.com',
            Insight_Username__c = 'testUser',
            Insight_Password__c = 'testPass',
            Request_Timeout__c = 120000
        );
        insert apiDetails;

        // Create Account (Client)
        Account acc = new Account(Name = 'Test Client', mm_INSIGHTS_Id__c = '101');
        insert acc;
        
        InsurancePolicy policy = new InsurancePolicy(
            Name = 'Test Policy',
            NameInsuredId = acc.Id,
            mm_External_Id__c = '3474387'
        );
        insert policy;
    }

    @IsTest
    static void test_fetchAllPoliciesFromInsight_success() {
        // Setup mock callout
        Test.setMock(HttpCalloutMock.class, new PolicyListMock());

        // Fetch an existing Account
        Account acc = [SELECT Id, mm_INSIGHTS_Id__c FROM Account WHERE mm_INSIGHTS_Id__c != null LIMIT 1];
        List<String> accList = new List<String>();
        accList.add(acc.Id);
        Test.startTest();
        fetchPolicyListFromInsight.fetchAllPoliciesFromInsight(accList);
        Test.stopTest();
    }

    @IsTest
    static void test_fetchAllPoliciesFromInsight_nullAccounts() {
        Test.startTest();
        fetchPolicyListFromInsight.fetchAllPoliciesFromInsight(null);
        Test.stopTest();
    }
    
    
    // Mock for non-200 response (to cover the else block)
    private class MockHttpResponse_Non200 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(400); // Non-200 response
            res.setBody('{"error": "Invalid request"}');
            return res;
        }
    }
    
    @IsTest
    static void test_Non200StatusCode_ShouldLogError() {
        // Test Data Setup
        Account acc = new Account(Name = 'Test Client', mm_INSIGHTS_Id__c = '102');
        insert acc;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponse_Non200());
        
        Test.startTest();
        fetchPolicyListFromInsight.fetchAllPoliciesFromInsight(new List<String>{acc.Id});
        Test.stopTest();
    }
    
}