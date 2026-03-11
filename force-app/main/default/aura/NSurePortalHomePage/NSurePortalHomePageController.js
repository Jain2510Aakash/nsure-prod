({
	doInit: function(component, event, helper) {
        var action = component.get("c.getUserPolicies"); // method in the apex class
        action.setCallback(this, function(a) {
            component.set("v.InsurancePolicies", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(action);

        var action_account = component.get("c.getDefultAccount"); // method in the apex class
        action_account.setCallback(this, function(a) {
            console.log(JSON.stringify(a.getReturnValue()));
            component.set("v.default_contact", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(action_account);
    },
    handleSelect: function(component, event, helper) {  
        event.preventDefault();
        var selectedId = event.target.dataset.id; 
        var navService = component.find("navService");
        let pageReferences = {
            
                type: "comm__namedPage",
                attributes: {
                    name: "policydetail__c"
        		},
                state: {  
                    recordId: selectedId 
                }  
        };
         console.log( 'State is ' + pageReferences.state );
         navService.navigate(pageReferences);
      }  
})