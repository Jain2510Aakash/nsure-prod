/*****
* Created by Sunil  [31-Oct-2025]
* Test Class: IPTTrigger_Test
* Description: Mark Policies as Active
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
*/ 
trigger IPTTrigger on InsurancePolicyTransaction (after insert, after update, before update, before insert) {
    TriggerManager__c triggerManager = TriggerManager__c.getInstance('InsurancePolicyTransaction');
    // Check if Disable__c is true → if so, skip trigger logic
    if (triggerManager != null && triggerManager.Disable__c) {
        System.debug('Trigger disabled for InsurancePolicyTransaction.');
        return;
    }
    if(trigger.isAfter && (trigger.isInsert || trigger.isUpdate)){
        IPTTriggerHelper.afterInsertUpdate(trigger.new);
    }
        if(trigger.isBefore && (trigger.isInsert || trigger.isUpdate)){
        IPTTriggerHelper.beforeInsertUpdate(trigger.new);
    }
}