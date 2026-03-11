@IsTest
public class ClientApiResponseTest {

    @IsTest
    static void testClientApiModel() {

        // -----------------------------
        // Build Client object
        // -----------------------------
        ClientApiResponse.Client cli = new ClientApiResponse.Client();
        cli.Name = 'Test Client';
        cli.TradingAs = 'ABC Pty Ltd';
        cli.Addressee = 'John Doe';
        cli.Ref = 'C123';
        cli.ABN = '12 345 678 910';
        cli.Contact = 'Primary Contact';
        cli.JobTitle = 'Manager';
        cli.AddressLine1 = 'Line 1';
        cli.AddressLine2 = 'Line 2';
        cli.AddressLine3 = 'Line 3';
        cli.Suburb = 'Sydney';
        cli.Postcode = '2000';
        cli.StateName = 'NSW';
        cli.StateId = 1;
        cli.CountryId = 61;
        cli.CountryName = 'Australia';
        cli.Telephone = '0200000000';
        cli.Telephone2 = '0200000001';
        cli.Email = 'test@email.com';
        cli.Fax = '0200000002';
        cli.Mobile = '0400000000';
        cli.Web = 'www.test.com';
        cli.AccountName = 'Test Account';
        cli.BankName = 'Test Bank';
        cli.BankBranchName = 'Main Branch';
        cli.BSBNumber = '123456';
        cli.ABARefNumber = 'AB123';
        cli.EmailPolicyDocuments = true;
        cli.RecordPermissionsGroupId = 10;
        cli.ProfileId = 20;
        cli.BranchId = 30;
        cli.SalesTeamId = 40;
        cli.ServiceTeamId = 50;
        cli.StandardIndustryCode = 'SIC123';
        cli.StandardIndustryCodeName = 'Industry Name';
        cli.NatureOfBusiness = 'Technology';
        cli.IndustryId = 100;

        // -----------------------------
        // Build Compliance object
        // -----------------------------
        ClientApiResponse.Compliance comp = new ClientApiResponse.Compliance();
        comp.Id = 1;
        comp.IssuedDate = '2023-01-01';
        comp.Version = 'v1';
        comp.ComplianceTypeName = 'License';
        comp.ComplianceTypeId = 10;

        // -----------------------------
        // Build root response object
        // -----------------------------
        ClientApiResponse response = new ClientApiResponse();
        response.Client = cli;
        response.Compliances = new List<ClientApiResponse.Compliance>{ comp };

        // -----------------------------
        // SERIALIZE + DESERIALIZE TEST
        // -----------------------------
        String jsonString = JSON.serialize(response);

        ClientApiResponse deserialized =
            (ClientApiResponse) JSON.deserialize(jsonString, ClientApiResponse.class);

    }
}