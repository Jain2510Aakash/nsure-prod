trigger LeadAfterUpdate on Lead (after update) {
    
    if (Trigger.isAfter && Trigger.isUpdate) {
        LeadConversionHandler.updateConvertedRecords(Trigger.new, Trigger.oldMap);
    }
}