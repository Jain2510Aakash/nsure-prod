@isTest
private class PolicyTransactionWrapperTest {

    @isTest
    static void testFullDeserialization() {
        String sampleJson = '{' +
            '"pageCount": 1,' +
            '"pageNumber": 1,' +
            '"Results": [' +
                '{' +
                    '"Id": 1001,' +
                    '"PolicyId": "POL001",' +
                    '"TransactionTypeName": "New",' +
                    '"EffectiveDate": "2025-09-01",' +
                    '"IsInstalmentPolicy": true,' +
                    '"HasMultiClient": false,' +
                    '"InsurerName": "Test Insurer",' +
                    '"TransactionTypeId": 1.0,' +
                    '"TransactionNumber": "TX1234",' +
                    '"UnderwriterFeeGST": 5.0,' +
                    '"UnderwriterFee": 10.0,' +
                    '"TotalNetCommFeeExGST": 50.0,' +
                    '"TotalLevies": 3.0,' +
                    '"TotalGST": 8.0,' +
                    '"TotalGrossPremiumExBrokerFee": 1000.0,' +
                    '"TotalCommission": 100.0,' +
                    '"TotalCommFee": 40.0,' +
                    '"TotalBasePremium": 900.0,' +
                    '"TotalARFee": 20.0,' +
                    '"TotalARCommission": 15.0,' +
                    '"stampDuty": 10.0,' +
                    '"BasePremium": 850.0,' +
                    '"PolicyPeriodId": 2001.0,' +
                    '"policyNumber": "PN123",' +
                    '"PDSVersion": "v1.0",' +
                    '"PDSSupplied": true,' +
                    '"OtherPremium": 25.0,' +
                    '"OtherLevy": 5.0,' +
                    '"otherCommissionGST": 2.0,' +
                    '"otherCommission": 10.0,' +
                    '"TotalNetPremium": 950.0,' +
                    '"NetIncomeTotal": 150.0,' +
                    '"NetFeeExGST": 45.0,' +
                    '"NetCommExGST": 55.0,' +
                    '"Location": "Sydney",' +
                    '"IsTakeUp": true,' +
                    '"IsPremiumFundingPaid": false,' +
                    '"IsPosted": true,' +
                    '"PostedWhen": "2025-09-15T12:00:00Z",' +
                    '"IsPaid": true,' +
                    '"IsLapsed": false,' +
                    '"IsFullyPaid": true,' +
                    '"IsClosed": false,' +
                    '"InvoiceComments": "Paid on time",' +
                    '"InterestedParties": "Party A, Party B",' +
                    '"InsurerGST": 7.5,' +
                    '"IncomeTotal": 160.0,' +
                    '"GrossInsurerPremium": 950.0,' +
                    '"FSL": 12.0,' +
                    '"FSGSuppliedDate": "2025-08-25",' +
                    '"ExpirationDate": "2026-09-01",' +
                    '"ClosingComments": "Policy closed",' +
                    '"CommissionGST": 5.0,' +
                    '"CommFeeExGST": 20.0,' +
                    '"commission": 95.0,' +
                    '"brokerFeeGST": 3.0,' +
                    '"brokerFee": 25.0,' +
                    '"ARTotalPayable": 110.0,' +
                    '"ARFeeGST": 2.0,' +
                    '"ARFee": 10.0,' +
                    '"ARCommissionGST": 1.5,' +
                    '"ARCommission": 12.0,' +
                    '"InvoiceNumber": "INV1001",' +
                    '"accountId": "ACC123",' +
                    '"Name": "Test Policy",' +
                    '"PolicyTeamId": 3001,' +
                    '"ToDate": "2026-09-01",' +
                    '"CommFeeGST": 2.5' +
                '}' +
            ']' +
        '}';

        // Deserialize
        PolicyTransactionWrapper wrapper = (PolicyTransactionWrapper) JSON.deserialize(sampleJson, PolicyTransactionWrapper.class);

        System.assertNotEquals(null, wrapper, 'Wrapper should not be null');
        System.assertEquals(1, wrapper.pageCount);
        System.assertEquals(1, wrapper.pageNumber);
        System.assertEquals(1, wrapper.Results.size());

        PolicyTransactionWrapper.PolicyTransactionRecord rec = wrapper.Results[0];
        System.assertEquals(1001, rec.Id);
        System.assertEquals('POL001', rec.PolicyId);
        System.assertEquals('New', rec.TransactionTypeName);
        System.assertEquals(Date.newInstance(2025, 9, 1), rec.EffectiveDate);
        System.assertEquals(true, rec.IsInstalmentPolicy);
        System.assertEquals(false, rec.HasMultiClient);
        System.assertEquals('Test Insurer', rec.InsurerName);
        System.assertEquals(1.0, rec.TransactionTypeId);
        System.assertEquals('TX1234', rec.TransactionNumber);
        System.assertEquals(5.0, rec.UnderwriterFeeGST);
        System.assertEquals(10.0, rec.UnderwriterFee);
        System.assertEquals(50.0, rec.TotalNetCommFeeExGST);
        System.assertEquals(3.0, rec.TotalLevies);
        System.assertEquals(8.0, rec.TotalGST);
        System.assertEquals(1000.0, rec.TotalGrossPremiumExBrokerFee);
        System.assertEquals(100.0, rec.TotalCommission);
        System.assertEquals(40.0, rec.TotalCommFee);
        System.assertEquals(900.0, rec.TotalBasePremium);
        System.assertEquals(20.0, rec.TotalARFee);
        System.assertEquals(15.0, rec.TotalARCommission);
        System.assertEquals(10.0, rec.stampDuty);
        System.assertEquals(850.0, rec.BasePremium);
        System.assertEquals(2001.0, rec.PolicyPeriodId);
        System.assertEquals('PN123', rec.policyNumber);
        System.assertEquals('v1.0', rec.PDSVersion);
        System.assertEquals(true, rec.PDSSupplied);
        System.assertEquals(25.0, rec.OtherPremium);
        System.assertEquals(5.0, rec.OtherLevy);
        System.assertEquals(2.0, rec.otherCommissionGST);
        System.assertEquals(10.0, rec.otherCommission);
        System.assertEquals(950.0, rec.TotalNetPremium);
        System.assertEquals(150.0, rec.NetIncomeTotal);
        System.assertEquals(45.0, rec.NetFeeExGST);
        System.assertEquals(55.0, rec.NetCommExGST);
        System.assertEquals('Sydney', rec.Location);
        System.assertEquals(true, rec.IsTakeUp);
        System.assertEquals(false, rec.IsPremiumFundingPaid);
        System.assertEquals(true, rec.IsPosted);
        System.assertEquals('2025-09-15T12:00:00Z', rec.PostedWhen);
        System.assertEquals(true, rec.IsPaid);
        System.assertEquals(false, rec.IsLapsed);
        System.assertEquals(true, rec.IsFullyPaid);
        System.assertEquals(false, rec.IsClosed);
        System.assertEquals('Paid on time', rec.InvoiceComments);
        System.assertEquals('Party A, Party B', rec.InterestedParties);
        System.assertEquals(7.5, rec.InsurerGST);
        System.assertEquals(160.0, rec.IncomeTotal);
        System.assertEquals(950.0, rec.GrossInsurerPremium);
        System.assertEquals(12.0, rec.FSL);
        System.assertEquals('2025-08-25', rec.FSGSuppliedDate);
        System.assertEquals('2026-09-01', rec.ExpirationDate);
        System.assertEquals('Policy closed', rec.ClosingComments);
        System.assertEquals(5.0, rec.CommissionGST);
        System.assertEquals(20.0, rec.CommFeeExGST);
        System.assertEquals(95.0, rec.commission);
        System.assertEquals(3.0, rec.brokerFeeGST);
        System.assertEquals(25.0, rec.brokerFee);
        System.assertEquals(110.0, rec.ARTotalPayable);
        System.assertEquals(2.0, rec.ARFeeGST);
        System.assertEquals(10.0, rec.ARFee);
        System.assertEquals(1.5, rec.ARCommissionGST);
        System.assertEquals(12.0, rec.ARCommission);
        System.assertEquals('INV1001', rec.InvoiceNumber);
        System.assertEquals('ACC123', rec.accountId);
        System.assertEquals('Test Policy', rec.Name);
        System.assertEquals(3001, rec.PolicyTeamId);
        System.assertEquals(Date.newInstance(2026, 9, 1), rec.ToDate);
        System.assertEquals(2.5, rec.CommFeeGST);
    }
}