@isTest
public class Test_XfilesProcessFiles {
    @testSetup static void setup(){

        XFILES__Cloud_Storage_Provider__c csp = new XFILES__Cloud_Storage_Provider__c();
        csp.Name = 'X Files Sandbox';
        csp.XFILES__Provider_Type__c = 'SharePoint';
        csp.XFILES__Service_Endpoint_URL__c='https://google.com';
        csp.XFILES__Username__c = XFILES.XfileCryptoController.encrypt('3lYQMA57G9cm8SXhnBWRFr7iOpo42svbXNJi2FaQmtHXgL51bsbdeitqlhJuTIYLgKBsq96haxGbHIUXYNh++A==');
        csp.XFILES__Password__c = XFILES.XfileCryptoController.encrypt('F2FYAFyXfdSa4perZImf51gVO9KmrOYDI8S9EGCV5dy/tJpnUtybb2VCTYaFv4STOcqF6r8NipNe/aZuCzlR9g==');
        csp.XFILES__GDrive_Root_Folder_Id__c='01MPO6BI6YNBG2IC4G4FDYJRLZ7MMWRIMQ';
        csp.XFILES__Root_Folder_Name__c='XfilesPro Sandbox';
        csp.XFILES__API_Auth_Token__c= XFILES.XfileCryptoController.encrypt('Jv7GusQcrCaOcaRoro/3Cy91ZvwfpcQ/bozeQ5aU+PG3GG0oZAZZBBCpn81+WkJMcSEvyrV6CnGDajmrzh6bN5HJ5OPyR+3erVm62Og6FTmWafcmQ3HnU5F0zQ2wCQIh');
        insert csp;
        
        XFILES__Xfile_Manage_Folder_Hierarchy__c xmfh = new XFILES__Xfile_Manage_Folder_Hierarchy__c();
        xmfh.Name = 'Account';
        xmfh.XFILES__Folder_Id__c = '01MPO6BI55TQHPEVZ2SZH34BCEF3HSTI6Z';
        xmfh.XFILES__Provider_Id__c = csp.Id;
        xmfh.XFILES__Provider_Name__c = csp.Name;
        xmfh.XFILES__Provider_Type__c = 'SharePoint';
        xmfh.XFILES__Is_Active__c = true;
        insert xmfh;
        
        
        XFILES__Xfile_Manage_Folder_Hierarchy__c xmfh1 = new XFILES__Xfile_Manage_Folder_Hierarchy__c();
        xmfh1.Name = 'Opportunity';
        xmfh1.XFILES__Folder_Id__c = '01MPO6BI55TQHPEVZ2SZH34BCEF3HSTI6Z';
        xmfh1.XFILES__Provider_Id__c = csp.Id;
        xmfh1.XFILES__Provider_Name__c = csp.Name;
        xmfh1.XFILES__Provider_Type__c = 'SharePoint';
        xmfh1.XFILES__Is_Active__c = true;
        insert xmfh1;
        
        XFILES__Xfile_Manage_Folder_Hierarchy__c xmfh11 = new XFILES__Xfile_Manage_Folder_Hierarchy__c();
        xmfh11.Name = 'InsurancePolicy';
        xmfh11.XFILES__Folder_Id__c = '01MPO6BI55TQHPEVZ2SZH34BCEF3HSTI6Z';
        xmfh11.XFILES__Provider_Id__c = csp.Id;
        xmfh11.XFILES__Provider_Name__c = csp.Name;
        xmfh11.XFILES__Provider_Type__c = 'SharePoint';
        xmfh11.XFILES__Is_Active__c = true;
        insert xmfh11;
        
        XFILES__Xfile_Manage_Folder_Hierarchy__c xmfh111 = new XFILES__Xfile_Manage_Folder_Hierarchy__c();
        xmfh111.Name = 'Claim';
        xmfh111.XFILES__Folder_Id__c = '01MPO6BI55TQHPEVZ2SZH34BCEF3HSTI6Z';
        xmfh111.XFILES__Provider_Id__c = csp.Id;
        xmfh111.XFILES__Provider_Name__c = csp.Name;
        xmfh111.XFILES__Provider_Type__c = 'SharePoint';
        xmfh111.XFILES__Is_Active__c = true;
        insert xmfh111;
        
        XFILES__Xfile_Manage_Folder_Hierarchy__c xmfh1111= new XFILES__Xfile_Manage_Folder_Hierarchy__c();
        xmfh1111.Name = 'Case';
        xmfh1111.XFILES__Folder_Id__c = '01MPO6BI55TQHPEVZ2SZH34BCEF3HSTI6Z';
        xmfh1111.XFILES__Provider_Id__c = csp.Id;
        xmfh1111.XFILES__Provider_Name__c = csp.Name;
        xmfh1111.XFILES__Provider_Type__c = 'SharePoint';
        xmfh1111.XFILES__Is_Active__c = true;
        insert xmfh1111;
        
        Account acc = new Account();
        acc.Name='Test';
        insert acc;
        
        Opportunity opp=new Opportunity();
        opp.Name='TestNew';
        opp.AccountId = acc.id;
        opp.StageName= 'Closed Lost';
        opp.CloseDate= date.parse('11/2/2022');
        insert opp;
        
        Case c = new Case();
        c.AccountId = acc.id;
        insert c;
        
        Claim cl = new Claim();
        cl.AccountId = acc.id;
        cl.Name = 'test';
        insert cl;
        
        InsurancePolicy ip = new InsurancePolicy();
        ip.mm_Cover_Type__c ='test';
        ip.Name ='test';
        ip.NameInsuredId = acc.id;
        insert ip;        
                                                                          
        XFILES__xFiles_Custom_Setting__c cs = new XFILES__xFiles_Custom_Setting__c();
        cs.XFILES__Send_Email_Error_Notification__c = true;
        insert cs;                                                                   
    }
     
    static testMethod void testMethodProcessAttachments(){
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
         InsurancePolicy ip = [SELECT Id FROM InsurancePolicy LIMIT 1];
         Claim cl = [SELECT Id FROM Claim LIMIT 1];
         Case c = [SELECT Id FROM Case LIMIT 1];
         Account acc = [SELECT Id FROM Account LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new Test_XfilesProcessFiles.Mock());
        
        Attachment attach = new Attachment();
        attach.Name = 'testing';
        attach.body = Blob.valueOf('a'.repeat(5242880));
        attach.parentId = opp.id;
        System.assert(opp.id != null);
        
        Attachment attach1 = new Attachment();
        attach1.Name = 'testing';
        attach1.body = Blob.valueOf('a'.repeat(5242880));
        attach1.parentId = acc.id;
        System.assert(acc.id != null);
        
        Attachment attach2 = new Attachment();
        attach2.Name = 'testing';
        attach2.body = Blob.valueOf('a'.repeat(5242880));
        attach2.parentId = cl.id;
        System.assert(cl.id != null);
        
        Attachment attach3 = new Attachment();
        attach3.Name = 'testing';
        attach3.body = Blob.valueOf('a'.repeat(5242880));
        attach3.parentId = c.id;
        System.assert(c.id != null);
        
        Attachment attach4 = new Attachment();
        attach4.Name = 'testing';
        attach4.body = Blob.valueOf('a'.repeat(5242880));
        attach4.parentId = ip.id;
        System.assert(ip.id != null);
        
        Test.startTest();
        insert attach;
        insert attach1;
        insert attach2;
        insert attach3;
        insert attach4;
        Test.stopTest();
    }
    
    static testMethod void testMethodProcessContentDocument(){
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        InsurancePolicy ip = [SELECT Id FROM InsurancePolicy LIMIT 1];
         Claim cl = [SELECT Id FROM Claim LIMIT 1];
         Case c = [SELECT Id FROM Case LIMIT 1];
         Account acc = [SELECT Id FROM Account LIMIT 1];
        
        ContentVersion contentversion = new ContentVersion();
        contentversion.versionData = Blob.valueOf('a'.repeat(5242880));
        contentversion.title = 'File Title';
        contentversion.pathOnClient ='image.png';
        Insert contentversion;
        Id ids = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:
                  contentversion.Id FOR UPDATE].ContentDocumentId;
        ContentDocumentLink cdls = new ContentDocumentLink();
        cdls.LinkedEntityId = opp.Id;
        cdls.ContentDocumentId = ids;
        cdls.ShareType = 'v';
        system.assert(opp.id != null);
        
        
        ContentVersion contentversion1 = new ContentVersion();
        contentversion1.versionData = Blob.valueOf('a'.repeat(5242880));
        contentversion1.title = 'File Title';
        contentversion1.pathOnClient ='image.png';
        Insert contentversion1;
        Id ids1 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:
                  contentversion1.Id FOR UPDATE].ContentDocumentId;
        ContentDocumentLink cdls1 = new ContentDocumentLink();
        cdls1.LinkedEntityId = cl.Id;
        cdls1.ContentDocumentId = ids1;
        cdls1.ShareType = 'v';
        system.assert(cl.id != null);
        
         ContentVersion contentversion2 = new ContentVersion();
        contentversion2.versionData = Blob.valueOf('a'.repeat(5242880));
        contentversion2.title = 'File Title';
        contentversion2.pathOnClient ='image.png';
        Insert contentversion2;
        Id ids2 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:
                  contentversion2.Id FOR UPDATE].ContentDocumentId;
        ContentDocumentLink cdls2 = new ContentDocumentLink();
        cdls2.LinkedEntityId = acc.Id;
        cdls2.ContentDocumentId = ids2;
        cdls2.ShareType = 'v';
        system.assert(acc.id != null);
        
         ContentVersion contentversion3 = new ContentVersion();
        contentversion3.versionData = Blob.valueOf('a'.repeat(5242880));
        contentversion3.title = 'File Title';
        contentversion3.pathOnClient ='image.png';
        Insert contentversion3;
        Id ids3 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:
                  contentversion3.Id FOR UPDATE].ContentDocumentId;
        ContentDocumentLink cdls3 = new ContentDocumentLink();
        cdls3.LinkedEntityId = c.Id;
        cdls3.ContentDocumentId = ids3;
        cdls3.ShareType = 'v';
        system.assert(c.id != null);
        
         ContentVersion contentversion4 = new ContentVersion();
        contentversion4.versionData = Blob.valueOf('a'.repeat(5242880));
        contentversion4.title = 'File Title';
        contentversion4.pathOnClient ='image.png';
        Insert contentversion4;
        Id ids4 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:
                  contentversion4.Id FOR UPDATE].ContentDocumentId;
        ContentDocumentLink cdls4 = new ContentDocumentLink();
        cdls4.LinkedEntityId = ip.Id;
        cdls4.ContentDocumentId = ids4;
        cdls4.ShareType = 'v';
        system.assert(ip.id != null);
        
        Test.setMock(HttpCalloutMock.class, new Test_XfilesProcessFiles.Mock());
        //Test.setMock(HttpCalloutMock.class, new XFILES.Test_MockHttpGetAccessToken('accTokUsingRefToken'));
        Test.StartTest();
        Insert cdls;
         Insert cdls1;
         Insert cdls2;
         Insert cdls3;
         Insert cdls4;
        Test.StopTest();
    }
    
    //Mock to handle success request
    private class Mock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            //To get accesstoken
            res.setBody('{"access_token": "ya29.GlsOBCiWsj-tEtxGuIj_SgmdXPbiWXFEdN14mlBfBzn0z-g8byo4oOVAzfw47A7IfGJxZksmC0ZepP_0eqUDv6Nyn1mGnrKhinqtbfpMz9h6s3t0fmRQhqst84L6","expires_in": 3600,"refresh_token": "1/W80y6DVHSzhqbht-RpQgbd8_0hWJPBZ-e2X5sD3plgh8CAFP7QuWDzA7IXxqmi8z","token_type": "Bearer"},responseFrom=GoogleDrive,status=OK,statusCode=200');               
            res.setStatusCode(200); 
            res.setStatus('OK');
            return res;
        }
    }
}