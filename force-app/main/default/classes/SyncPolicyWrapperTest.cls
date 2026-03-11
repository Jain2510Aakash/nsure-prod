@IsTest
public class SyncPolicyWrapperTest {
    @IsTest
    static void testSyncPolicyWrapper() {

        SyncPolicyWrapper.PolicyRecord pr = new SyncPolicyWrapper.PolicyRecord();
        pr.Id = 1;
        pr.CreatedWho = 'Tester';
        pr.CreatedWhen = Datetime.now();
        pr.UpdatedWho = 'Tester 2';
        pr.UpdatedWhen = Datetime.now();
        pr.RowVersion = 'v1';
        pr.Description = 'Test Policy';
        pr.ClientId = 10;
        pr.BranchId = 20;
        pr.ClassOfRiskId = 30;
        pr.ClassOfRisk = 'Risk';
        pr.ComplianceTypeId = 40;
        pr.InsurerId = 50;
        pr.TypeId = 60;
        pr.TypeDescription = 'Type Desc';
        pr.StatusId = 70;
        pr.IsCurrent = true;
        pr.PolicyNumber = 'PN-001';
        pr.EffectiveDate = Date.today();
        pr.FromDate = Date.today().addDays(-10);
        pr.ToDate = Date.today().addDays(10);
        pr.Insured = 'John Doe';
        pr.Balance = 100.50;
        pr.NumTransactions = 2;
        pr.CurrentPolicy = 1;
        pr.IsInstalmentPolicy = false;
        pr.IsInstalmentPayment = false;
        pr.Period = 12;
        pr.IsHidden = false;
        pr.AnzsicInactive = false;
        pr.SICIsExternal = false;
        pr.CancellationStatusId = 1;
        pr.LatestPolicyPeriodId = 2;
        pr.HasCoinsurance = false;
        pr.HasMultiClient = false;
        pr.ClientName = 'Client ABC';
        pr.ClientTradingAs = 'ABC Trading';
        pr.ClientRef = 'CL-01';
        pr.ClientContact = 'Contact A';
        pr.ClientTelephone = '9999999999';
        pr.ClientMobile = '8888888888';
        pr.ClientEmail = 'test@example.com';
        pr.ClientStatusId = 1;
        pr.InsurerName = 'Insurer X';
        pr.InsurerTradingAs = 'X Trading';
        pr.InsurerRef = 'IN-01';
        pr.InsurerContact = 'Contact I';
        pr.InsurerTelephone = '7777777777';
        pr.InsurerMobile = '6666666666';
        pr.InsurerEmail = 'insurer@example.com';
        pr.CanEditPolicyRenewalType = true;
        pr.IsLatestTransactionPosted = true;
        pr.IsLatestTransactionSunrise = false;
        pr.IsLatestTransactionSVU = false;
        pr.IsLatestTransactionManual = true;
        pr.UnderwriterId = 55;
        pr.UnderwriterName = 'UW Name';
        pr.UnderwriterRef = 'UW-01';
        pr.UnderwriterEmail = 'uw@example.com';
        pr.IsScheduledPayment = false;
        pr.NoPolicyValidation = false;
        pr.InstalmentPaymentDepositCount = 1;
        pr.InstalmentPaymentIncludeBrokerFeeInDeposit = false;
        pr.InstalmentPaymentSpreadAnnualPremiums = true;
        pr.InstalmentPaymentSpreadReturnPremiums = false;
        pr.AnzsicAutoComplete = 'AC';
        pr.StandardIndustryCode = 'SIC';
        pr.PolicyTeamId = 3;

        SyncPolicyWrapper wrapper = new SyncPolicyWrapper();
        wrapper.Results = new List<SyncPolicyWrapper.PolicyRecord>{ pr };
        wrapper.PageCount = 1;
        wrapper.PageNumber = 1;

        System.assertEquals(1, wrapper.Results.size());
        System.assertEquals(1, wrapper.PageCount);
        System.assertEquals(1, wrapper.PageNumber);
        System.assertEquals('Tester', wrapper.Results[0].CreatedWho);
    }
}