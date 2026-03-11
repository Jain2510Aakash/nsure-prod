/*****
* Created by Aakash Jain[05-12-2025]
* Test Class: ClientApiResponseTest(100%)
* Description: 
* Referenced From : 
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
 
****************************************************/
public class ClientApiResponse {
    public Client Client {get; set;}
    public List<Compliance> Compliances {get; set;}

    public class Client {
        public String Name;
        public String TradingAs;
        public String Addressee;
        public String Ref;
        public String ABN;
        public String Contact;
        public String JobTitle;
        public String AddressLine1;
        public String AddressLine2;
        public String AddressLine3;
        public String Suburb;
        public String Postcode;
        public String StateName;
        public Integer StateId;
        public Integer CountryId;
        public String CountryName;
        public String Telephone;
        public String Telephone2;
        public String Email;
        public String Fax;
        public String Mobile;
        public String Web;
        public String AccountName;
        public String BankName;
        public String BankBranchName;
        public String BSBNumber;
        public String ABARefNumber;
        public Boolean EmailPolicyDocuments;
        public Integer RecordPermissionsGroupId;
        public Integer ProfileId;
        public Integer BranchId;
        public Integer SalesTeamId;
        public Integer ServiceTeamId;
        public String StandardIndustryCode;
        public String StandardIndustryCodeName;
        public String NatureOfBusiness;
        public Integer IndustryId;
    }

    public class Compliance {
        public Integer Id;
        public String IssuedDate;
        public String Version;
        public String ComplianceTypeName;
        public Integer ComplianceTypeId;
    }
}