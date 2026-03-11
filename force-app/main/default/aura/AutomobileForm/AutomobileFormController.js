({
    handleSectionToggle: function (cmp, event) {
        var openSections = event.getParam('openSections');

        
    },
    updateCustomProperty : function(component, event, helper) {
        
        //Calling server-side apex method
        var saveContactAction = component.get("c.updateCustom");
        
        saveContactAction.setParams({
            "cus": component.get("v.CustomerProperty"),
            "con": component.get("v.Account")
        });
       
         saveContactAction.setCallback(this, function(response) {
            var state = response.getState();
           //alert(state);
             //alert(response.getError()[0].message);
            if(state === "SUCCESS") {
                 var elements = document.getElementsByClassName("Accordion");
        			elements[0].style.display = 'none';
                var elements = document.getElementsByClassName("btn");
        			elements[0].style.display = 'none';
                var elements = document.getElementsByClassName("Message");
        			elements[0].style.display = 'block';
                //component.set("v.message", "CustomerProperty created successfully");
            }
            else if (state === "ERROR") {
                console.log('Problem saving CustomerProperty, response state: ' + state);
            }
            else {
                console.log('Unknown problem, response state: ' + state);
            }
        });

        
        $A.enqueueAction(saveContactAction);
    },
    onInit : function( component, event, helper ) {    
       helper.customCrdtlHelper(component);
        helper.hdfcCrdtlHelper(component);
    }
    
	
})