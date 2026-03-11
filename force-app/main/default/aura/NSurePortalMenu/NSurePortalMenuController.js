({
    doInit: function(component, event, helper) {
        var action = component.get("c.getCurrentUser"); // method in the apex class
        action.setCallback(this, function(a) {
            component.set("v.runningUser", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(action);

        var active = helper.getUrlParameter("active");
         console.log("active:" + active);
         if(active == "support")
         {
            var support_menu = component.find('Support');
            $A.util.addClass(support_menu, 'active');
         } 
         else if(active == "claim")
         {
            var claim_menu = component.find('Claim');
            $A.util.addClass(claim_menu, 'active');
         }
         else if(active == "account")
         {
            var claim_menu = component.find('Account');
            $A.util.addClass(claim_menu, 'active');
         }
         else
         {
            var home_menu = component.find('Home');
            $A.util.addClass(home_menu, 'active');
         }   
       
    },
	openClaim: function(component, event, helper) {
        event.preventDefault(); 
        
        var navService = component.find( "navService" );
        let pageReferences = {
            
                type: "comm__namedPage",
                attributes: {
                    name: "Claim__c"
        		},
                state: {  
                    active: "claim" 
                }  
        };
         console.log( 'State is ' + pageReferences.state );
         navService.navigate(pageReferences);

    },
    openSupport: function(component, event, helper) {
        event.preventDefault(); 
        var navService = component.find("navService");
        let pageReferences = {
            
                type: "comm__namedPage",
                attributes: {
                    name: "support__c"
        		},
                state: {  
                    active: "support" 
                }  
        };
         console.log( 'State is ' + pageReferences.state );
         navService.navigate(pageReferences);
    },
    openHome: function(component, event, helper) {
        event.preventDefault();  
        var navService = component.find("navService");
        let pageReferences = {
            
                type: "comm__namedPage",
                attributes: {
                    name: "Home"
        		},
                state: {  
                    active: "home" 
                }  
        };
         console.log( 'State is ' + pageReferences.state );
         navService.navigate(pageReferences);
    },
    showSmallMenu: function(component, event, helper) {
        var small_menu = component.find('dropdown');
        if($A.util.hasClass(small_menu, "show"))
        {
            $A.util.removeClass(small_menu, 'show');
        }
        else
        {
            $A.util.addClass(small_menu, 'show');
        }
        
    },
    openAccount: function(component, event, helper) {
        event.preventDefault(); 
        
        var navService = component.find( "navService" );
        let pageReferences = {
            
                type: "comm__namedPage",
                attributes: {
                    name: "account__c"
        		},
                state: {  
                    active: "account" 
                }  
        };
         console.log( 'State is ' + pageReferences.state );
         navService.navigate(pageReferences);

    }
})