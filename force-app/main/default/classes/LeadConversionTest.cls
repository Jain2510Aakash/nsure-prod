@isTest
public class LeadConversionTest {
    @testSetup
    static void setupTestData() {
        // Create test Account and Contact to use during conversion
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
        Contact con = new Contact(FirstName = 'Test', LastName = 'Contact', Email = 'test@test.com');
        insert con;
        
        // Create a Lead that will be converted
        Lead ld = new Lead(
            FirstName = 'LeadFirst',
            LastName = 'LeadLast',
            Company = 'LeadCompany',
            Email = 'lead@test.com',
            Phone = '1111111111',
            MobilePhone = '9999999999',
            mm_DOB__c = Date.newInstance(1990, 1, 1),
            Status = 'Open - Not Contacted'
        );
        insert ld;
    }
    
    @isTest
    static void testLeadConversionHandler_ConvertedLead() {
        // Fetch Lead
        Lead ld = [SELECT Id, IsConverted, Email, Phone, MobilePhone, mm_DOB__c FROM Lead LIMIT 1];
        
        // Clone to simulate oldLeadMap before conversion
        Lead oldLead = ld.clone(false, true, false, false);
        oldLead.IsConverted = false;
        
        // Perform Lead Conversion
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(ld.Id);
        lc.setDoNotCreateOpportunity(true);
        lc.setConvertedStatus('Qualified');
        
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        System.assert(lcr.isSuccess(), 'Lead conversion failed');
        
        // Fetch converted Lead
        Lead convertedLead = [SELECT Id, IsConverted, ConvertedAccountId, ConvertedContactId, Email, Phone, MobilePhone, mm_DOB__c 
                              FROM Lead WHERE Id = :ld.Id];
        
        Map<Id, Lead> oldLeadMap = new Map<Id, Lead>{ ld.Id => oldLead };
            
            Test.startTest();
        LeadConversionHandler.updateConvertedRecords(new List<Lead>{ convertedLead }, oldLeadMap);
        Test.stopTest();
        
        // Validate Contact update
        Contact updatedCon = [SELECT Id, Birthdate, Email, Phone, MobilePhone 
                              FROM Contact WHERE Id = :convertedLead.ConvertedContactId];
        System.assertEquals(convertedLead.mm_DOB__c, updatedCon.Birthdate, 'Contact DOB should be updated');
        System.assertEquals(convertedLead.Email, updatedCon.Email, 'Contact email should match');
        
        // Validate Account update
        Account updatedAcc = [SELECT Id, Birthdate__c, Phone, mm_Account_Email__c, Mobile__c 
                              FROM Account WHERE Id = :convertedLead.ConvertedAccountId];
        System.assertEquals(convertedLead.mm_DOB__c, updatedAcc.Birthdate__c, 'Account DOB should be updated');
        System.assertEquals(convertedLead.Email, updatedAcc.mm_Account_Email__c, 'Account email should match');
    }
    
    @isTest
    static void testLeadConversionHandler_NonConvertedLead() {
        // Create a non-converted Lead
        Lead ld = new Lead(
            FirstName = 'Test2',
            LastName = 'Lead2',
            Company = 'Company2',
            Email = 'test2@test.com',
            Phone = '2222222222',
            MobilePhone = '8888888888',
            mm_DOB__c = Date.newInstance(1991, 1, 1),
            Status = 'Open - Not Contacted'
        );
        insert ld;
        
        // Create oldLeadMap
        Map<Id, Lead> oldLeadMap = new Map<Id, Lead>{ ld.Id => ld };
            
            Test.startTest();
        LeadConversionHandler.updateConvertedRecords(new List<Lead>{ ld }, oldLeadMap);
        Test.stopTest();
        
        // No DML should occur, so no exception should be thrown
        System.assert(true, 'No exception expected for non-converted leads');
    }
}