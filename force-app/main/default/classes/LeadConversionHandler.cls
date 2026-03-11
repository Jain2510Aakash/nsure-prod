public class LeadConversionHandler {
    
    public static void updateConvertedRecords(List<Lead> newLeads, Map<Id, Lead> oldLeadMap) {
        List<Contact> contactsToUpdate = new List<Contact>();
        List<Account> accountsToUpdate = new List<Account>();
        
        for (Lead ld : newLeads) {
            Lead oldLead = oldLeadMap.get(ld.Id);
            
            // Run only when Lead gets converted
            if (ld.IsConverted == true && oldLead.IsConverted == false) {
                
                // --- Update Contact ---
                if (ld.ConvertedContactId != null) {
                    contactsToUpdate.add(new Contact(
                        Id = ld.ConvertedContactId,
                        Birthdate = ld.mm_DOB__c,
                        MobilePhone = ld.MobilePhone,
                        Phone = ld.Phone,
                        Email = ld.Email
                    ));
                }
                
                // --- Update Account ---
                if (ld.ConvertedAccountId != null) {
                    Account acc = new Account(Id = ld.ConvertedAccountId);
                    acc.Birthdate__c = ld.mm_DOB__c;
                    acc.phone = ld.phone;
                    acc.mm_Account_Email__c = ld.Email;
                    acc.Mobile__c = ld.MobilePhone;
                    accountsToUpdate.add(acc);
                }
            }
        }
        
        system.debug('contactsToUpdate->'+contactsToUpdate);
        system.debug('accountsToUpdate->'+accountsToUpdate);
        
        if (!contactsToUpdate.isEmpty()) {
            update contactsToUpdate;
        }
        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }
}