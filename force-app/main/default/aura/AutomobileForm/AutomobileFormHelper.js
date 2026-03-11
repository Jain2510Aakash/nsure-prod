({
	customCrdtlHelper : function(component, event, helper) {
	  	var action = component.get("c.PreFillContact");        
        action.setCallback(this, function(response){
            
            var state = response.getState();            
            
            if(state == "SUCCESS"){
              var result = response.getReturnValue();
               // alert(result);
               // alert('result ' + JSON.stringify(result));
               component.set('v.Account', result);
            }
        });        
        $A.enqueueAction(action);
	},
 
    hdfcCrdtlHelper : function(component, event, helper) {
	  	var action = component.get("c.PreFillCustomer");        
        action.setCallback(this, function(response){
            var state = response.getState();            
            if(state == "SUCCESS"){
              var result = response.getReturnValue();
               // alert('result ' + JSON.stringify(result));
               component.set('v.CustomerProperty', result);
            }
        });        
        $A.enqueueAction(action);
	}
 
    
})