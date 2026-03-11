({
	supportPopupShow: function(component, event, helper) {
           event.preventDefault();  
        var form_poupup = component.find('from-popup');
        $A.util.addClass(form_poupup, 'view-mode');
        
    },
    supportPopupHide: function(component, event, helper) {
           event.preventDefault();  
        var form_poupup = component.find('from-popup');
        $A.util.removeClass(form_poupup, 'view-mode');
        
    },
    saveSupport: function(component, event, helper) {
        event.preventDefault();  
        var form_poupup = component.find('from-popup');
        $A.util.removeClass(form_poupup, 'view-mode');
        
    },
    doInit: function(component, event, helper) {
        var action = component.get("c.getUserCases"); // method in the apex class
        action.setCallback(this, function(a) {
            component.set("v.Cases", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(action);
        var policies_action = component.get("c.getUserPolicies"); // method in the apex class
        policies_action.setCallback(this, function(a) {
            component.set("v.InsurancePolicies", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(policies_action);
        var claim_action = component.get("c.getUserClaims"); // method in the apex class
        claim_action.setCallback(this, function(a) {
            component.set("v.claims", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(claim_action);
    },
    saveCase: function(component, event, helper) {
        event.preventDefault(); // stop form submission
        var claim_id = component.find('claim').getElement().value;
        var description = component.find('description').getElement().value;
        var insurance_id= component.find('insurance').getElement().value;
        if((description == '' || description == null))
        {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Info!",
                "message": "Fields can not be empty",
                "type": "info"
            });
            toastEvent.fire();
            return;
        }

        var action = component.get("c.createCase"); // method in the apex class
        action.setParams({
            description: description,
            insurance_id:insurance_id,
            claim_id:claim_id
        });
        action.setCallback(this, function(response) {
            var state = response.getState();            
            if(state == "SUCCESS"){
                
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                    "message": "Record is successfully created",
                    "type": "success"
                });
                toastEvent.fire();
                var form_poupup = component.find('from-popup');
                $A.util.removeClass(form_poupup, 'view-mode');
                $A.get('e.force:refreshView').fire();
            }
            console.log('state:' + state);
        });
        $A.enqueueAction(action);
      },
      showCaseDetail: function(component, event, helper) {
        event.preventDefault();
        var case_selected_id = event.target.dataset.id;
        console.log('Case Id:' + case_selected_id); 
        var caseaction = component.get("c.getCaseById"); // method in the apex class
        caseaction.setParams({
        record_id: case_selected_id,
        })
        caseaction.setCallback(this, function(a) {
            var cases = a.getReturnValue();
            component.set("v.casedetail", cases[0]); // variable in the component
        });
        $A.enqueueAction(caseaction);
        var form_poupup = component.find('casedetails');
        $A.util.addClass(form_poupup, 'view-mode');
      },
      hideCaseDetail: function(component, event, helper) {
        event.preventDefault();
        component.set("v.casedetail.CaseNumber", '');
        component.set("v.casedetail.Subject", '');
        component.set("v.casedetail.Status", '');
        component.set("v.casedetail.Priority", '');
        component.set("v.casedetail.Insurance_Policy__r.Name", '');
        component.set("v.casedetail.Description",'');
        var form_poupup = component.find('casedetails');
        $A.util.removeClass(form_poupup, 'view-mode');
      }
})