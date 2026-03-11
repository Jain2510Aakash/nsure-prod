({
    claimPopupShow: function(component, event, helper) {
        event.preventDefault();  
        var form_poupup = component.find('from-popup');
        $A.util.addClass(form_poupup, 'claim-form');
        
    },
    claimPopupHide: function(component, event, helper) {
        event.preventDefault();  
        var form_poupup = component.find('from-popup');
        $A.util.removeClass(form_poupup, 'claim-form');
        
    },
    saveClaim: function(component, event, helper) {
        event.preventDefault(); 
        console.log('---------------'); 
        var policyId = component.find('policy').getElement().value;
        console.log('policyId:' + policyId);
        //var status = component.find('status').getElement().value;
        var claimReason = component.find('claimReason').getElement().value;
        var claimType = component.find('claimtype').getElement().value;
        var estAmount = component.find('estAmount').getElement().value;
        var lossType = component.find('lossType').getElement().value;
        var subjectDetails = component.find('subjectDetail').getElement().value;
        var couseDetails = component.find('couseDetail').getElement().value;
        var lossDate = component.find('lossDate').getElement().value;
        var reportDate = component.find('reportDate').getElement().value;
        var accountId = component.get("v.default_contact.AccountId");
        console.log('Testing..... '+ lossDate);
        console.log('accountId..... '+ accountId);
        var action = component.get("c.createClaim"); // method in the apex class
        action.setParams({
            
            status: '',
            name: '123',
            claimReason: claimReason,
            claimType: claimType,
            estAmount: estAmount,
            lossType: lossType,
            subjectDetails: subjectDetails,
            couseDetails: couseDetails,
            lossDate: new Date(lossDate),
            reportDate: new Date(reportDate),
            accountId:accountId,
            policyId:policyId
        });
        action.setCallback(this, function(a) {
          var state = a.getState();            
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
        });
        $A.enqueueAction(action);
    },
    doInit: function(component, event, helper) {
        var action = component.get("c.getUserClaims"); // method in the apex class
        action.setCallback(this, function(a) {
            component.set("v.Claims", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(action);
        
        var statusaction = component.get("c.getClaimStatus"); // method in the apex class
        statusaction.setCallback(this, function(a) {
            component.set("v.status", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(statusaction);
        
        var claimtypeaction = component.get("c.getClaimType"); // method in the apex class
        claimtypeaction.setCallback(this, function(a) {
            component.set("v.claimType", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(claimtypeaction);
        
        var losstypeaction = component.get("c.getLossType"); // method in the apex class
        losstypeaction.setCallback(this, function(a) {
            component.set("v.lossType", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(losstypeaction);

        var action_account = component.get("c.getDefultAccount"); // method in the apex class
        action_account.setCallback(this, function(a) {
            component.set("v.default_contact", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(action_account);

        var policies_action = component.get("c.getUserPolicies"); // method in the apex class
        policies_action.setCallback(this, function(a) {
            component.set("v.InsurancePolicies", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(policies_action);
        
    },
    handleOnSuccess : function(component, event, helper) {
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
    hideClaimDetail: function(component, event, helper) {
        event.preventDefault();
        component.set("v.claim_detail.Status", '');
        component.set("v.claim_detail.ClaimReason", '');
        component.set("v.claim_detail.ClaimType", '');
        component.set("v.claim_detail.EstimatedAmount", 0);
        component.set("v.claim_detail.LossType", '');
        component.set("v.claim_detail.mm_Subject_Of_Loss_Details__c", '');
        component.set("v.claim_detail.mm_Cause_Of_Loss_Details__c", '');
        var form_poupup = component.find('claimdetails');
        $A.util.removeClass(form_poupup, 'view-mode'); 
        
      },
      showClaimDetail: function(component, event, helper) {
        event.preventDefault();  
        var claim_selected_id = event.target.dataset.id;
        console.log('claim Id:' + claim_selected_id); 
        var claimaction = component.get("c.getClaimById"); // method in the apex class
        claimaction.setParams({
            record_id: claim_selected_id
        })
        claimaction.setCallback(this, function(a) {
            var claims = a.getReturnValue();
            var state = a.getState(); 
            console.log('state:' + state);
            component.set("v.claim_detail", claims[0]); // variable in the component
            var loss_date = $A.localizationService.formatDate(claims[0].LossDate, "yyyy-MM-ddTHH:mm:ss");
            console.log('loss_date:' + loss_date);
            component.set("v.claim_detail.LossDate", loss_date);
            var report_date = $A.localizationService.formatDate(claims[0].ReportDate, "yyyy-MM-ddTHH:mm:ss");
            console.log('report_date:' + report_date);
            component.set("v.claim_detail.ReportDate", report_date);
        });
        $A.enqueueAction(claimaction);
        var form_poupup = component.find('claimdetails');
        $A.util.addClass(form_poupup, 'view-mode');
        
    }
})