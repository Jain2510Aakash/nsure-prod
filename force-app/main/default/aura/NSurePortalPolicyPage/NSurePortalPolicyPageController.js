({
  doInit: function(component, event, helper) {
    var policyTypeaction = component.get("c.getPolicyType"); // method in the apex class
    policyTypeaction.setCallback(this, function(a) {
        component.set("v.policyType", a.getReturnValue()); // variable in the component
    });
    $A.enqueueAction(policyTypeaction);
    var policyStatusaction = component.get("c.getPolicyStatus"); // method in the apex class
    policyStatusaction.setCallback(this, function(a) {
        component.set("v.policyStatus", a.getReturnValue()); // variable in the component
    });
    $A.enqueueAction(policyStatusaction);

    //var recordId = component.get("v.pageReference").state.c__recordId;
    var recordId = helper.getUrlParameter('recordId');
    console.log('recordId:' + recordId);
    var policyaction = component.get("c.getPoliciyById"); // method in the apex class
    policyaction.setParams({
      record_id: recordId,
    })
    policyaction.setCallback(this, function(a) {
        var policies = a.getReturnValue();
        var formattedDate = $A.localizationService.formatDate(policies[0].ExpirationDate, "yyyy-MM-ddTHH:mm:ss");
        console.log('formattedDate:' + formattedDate);
        component.set("v.policy", policies[0]); // variable in the component
        component.set("v.policy.ExpirationDate", formattedDate);
    });
    $A.enqueueAction(policyaction);
  
    var action_account = component.get("c.getDefultAccount"); // method in the apex class
        action_account.setCallback(this, function(a) {
            component.set("v.default_contact", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(action_account);

        var action_contact = component.get("c.getContacts"); // method in the apex class
        action_contact.setCallback(this, function(a) {
            component.set("v.contacts", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(action_contact);

        var action_customer_property = component.get("c.getCustomerPropertyByPolicyId"); // method in the apex class
        action_customer_property.setParams({
            record_id: recordId,
          })
        action_customer_property.setCallback(this, function(a) {
            component.set("v.customerproperties", a.getReturnValue()); // variable in the component
        });
        $A.enqueueAction(action_customer_property);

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
  savePolicy: function(component, event, helper) {
    event.preventDefault();  
    var description = component.find('description').getElement().value;
    var policyType = component.find('policyType').getElement().value;
    var policyStatus = component.find('policyStatus').getElement().value;
    var expDate = component.find('expDate').getElement().value;
    var grosswritten = component.find('grosswritten').getElement().value;
    var policyId = component.get("{!v.policy.Id}");
    console.log("description:" + description);
    console.log("policyType:" + policyType);
    console.log("policyStatus:" + policyStatus);
    console.log("expDate:" + expDate);
    console.log("grosswritten:" + grosswritten);
    console.log("policy_id:" + policyId);
    var action = component.get("c.createInsurancePolicy"); // method in the apex class
    action.setParams({
        description: description,
        policyType: policyType,
        policyStatus: policyStatus,
        expDate: new Date(expDate),
        grosswritten: grosswritten,
        recordId: policyId
    });
    action.setCallback(this, function(a) {
        var state = a.getState();            
          if(state == "SUCCESS"){
          var toastEvent = $A.get("e.force:showToast");
          toastEvent.setParams({
              "title": "Success!",
              "message": "Record is successfully updated",
              "type": "success"
          });
          toastEvent.fire();
            /*var form_poupup = component.find('from-popup');
            $A.util.removeClass(form_poupup, 'view-mode');
            $A.get('e.force:refreshView').fire();*/
          }
      });
      $A.enqueueAction(action);
  },
  openHome: function(component, event, helper) {
    event.preventDefault();  
    var navService = component.find("navService");
    let pageReferences = {
        
            type: "comm__namedPage",
            attributes: {
                name: "Home"
        }
    };
     console.log( 'State is ' + pageReferences.state );
     navService.navigate(pageReferences);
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
showCustomerProperty: function(component, event, helper) {
    event.preventDefault();  
    var customer_property_selected_id = event.target.dataset.id;
    console.log('Customer Property Id:' + customer_property_selected_id);
    if(!customer_property_selected_id)
    {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Info!",
            "message": "customer property is not available.",
            "type": "info"
        });
        toastEvent.fire();
    }
    var customer_property_action = component.get("c.getCustomerPropertyByAssetId"); // method in the apex class
    customer_property_action.setParams({
        record_id: customer_property_selected_id,
        })
        customer_property_action.setCallback(this, function(a) {
            var properties = a.getReturnValue();
            console.log("RecordType:" + properties[0].RecordType.DeveloperName);
            component.set("v.customerproperty", properties[0]); // variable in the component
            console.log("RecordType:" + properties[0].RecordType.DeveloperName);
            if(properties[0].RecordType.DeveloperName == 'Hound')
            {
                var form_poupup = component.find('Hound');
                $A.util.addClass(form_poupup, 'view-mode'); 
            }

            if(properties[0].RecordType.DeveloperName == 'Home')
            {
                var form_poupup = component.find('Home');
                $A.util.addClass(form_poupup, 'view-mode'); 
            }

            if(properties[0].RecordType.DeveloperName == 'mm_Automobile')
            {
                var form_poupup = component.find('mm_Automobile');
                $A.util.addClass(form_poupup, 'view-mode'); 
            }

            if(properties[0].RecordType.DeveloperName == 'mm_Building')
            {
                var form_poupup = component.find('mm_Building');
                $A.util.addClass(form_poupup, 'view-mode'); 
            }

            if(properties[0].RecordType.DeveloperName == 'mm_Business')
            {
                var form_poupup = component.find('mm_Business');
                $A.util.addClass(form_poupup, 'view-mode'); 
            }

        });
        $A.enqueueAction(customer_property_action);
   
},
hideCustomerProperty: function(component, event, helper) {
    event.preventDefault();
    var customer_property = component.get("v.customerproperty");
    if(customer_property.RecordType.DeveloperName == 'Hound')
    {
        var form_poupup = component.find('Hound');
        $A.util.removeClass(form_poupup, 'view-mode');
    }

    if(customer_property.RecordType.DeveloperName == 'Home')
    {
        var form_poupup = component.find('Home');
        $A.util.removeClass(form_poupup, 'view-mode');
    }

    if(customer_property.RecordType.DeveloperName == 'mm_Automobile')
    {
        var form_poupup = component.find('mm_Automobile');
        $A.util.removeClass(form_poupup, 'view-mode');
    }

    if(customer_property.RecordType.DeveloperName == 'mm_Building')
    {
        var form_poupup = component.find('mm_Building');
        $A.util.removeClass(form_poupup, 'view-mode');
    }

    if(customer_property.RecordType.DeveloperName == 'mm_Business')
    {
        var form_poupup = component.find('mm_Business');
        $A.util.removeClass(form_poupup, 'view-mode');
    }
  
},
showContactDetail: function(component, event, helper) {
    event.preventDefault();
    var contact_selected_id = event.target.dataset.id;
    component.set("v.contact_id", contact_selected_id);
    console.log('Contact Id:' + contact_selected_id); 
    var contact_action = component.get("c.getContactById"); // method in the apex class
    contact_action.setParams({
    record_id: contact_selected_id
    })
    contact_action.setCallback(this, function(a) {
        var contacts = a.getReturnValue();
        component.set("v.contact_detail", contacts[0]); // variable in the component
    });
    $A.enqueueAction(contact_action);
    var form_poupup = component.find('contactdetails');
    $A.util.addClass(form_poupup, 'view-mode');
  },
  hideContactDetail: function(component, event, helper) {
    event.preventDefault();
    component.set("v.contact_detail.FirstName", "");
    component.set("v.contact_detail.LastName", "");
    component.set("v.contact_detail.MobilePhone", "");
    component.set("v.contact_detail.Phone", "");
    component.set("v.contact_detail.Birthdate", null);
    var form_poupup = component.find('contactdetails');
    $A.util.removeClass(form_poupup, 'view-mode');
  },
  saveContact: function(component, event, helper) {
        event.preventDefault();  
        var first_name = component.find('firstname').getElement().value;
        var last_name = component.find('lastname').getElement().value;
        var mobile = component.find('mobile').getElement().value;
        var phone = component.find('phone').getElement().value;
        var birthday = component.find('birthday').getElement().value;
        var record_id = component.get("v.contact_id");
        console.log("first_name" + first_name);
        console.log("last_name:" + last_name);
        console.log("mobile:" + mobile);
        console.log("phone:" + phone);
        console.log("birthday:" + birthday);
        var action = component.get("c.createContact");
        action.setParams({
            
            first_name: first_name,
            last_name: last_name,
            mobile: mobile,
            phone: phone,
            dob: new Date(birthday),
            record_id: record_id            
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
              var form_poupup = component.find('contactdetails');
              $A.util.removeClass(form_poupup, 'view-mode');
              $A.get('e.force:refreshView').fire();
              }
          });
          $A.enqueueAction(action);
      },
    claimPopupShow: function(component, event, helper) {
        event.preventDefault();  
        var form_poupup = component.find('from-popup-case');
        $A.util.removeClass(form_poupup, 'view-mode');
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
        console.log("--------saveClaim---------");  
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
        var policyId = component.get("{!v.policy.Id}");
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
            policyId : policyId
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
supportPopupShow: function(component, event, helper) {
        event.preventDefault(); 
        var form_poupup = component.find('from-popup');
        $A.util.removeClass(form_poupup, 'claim-form'); 
     var form_poupup = component.find('from-popup-case');
     $A.util.addClass(form_poupup, 'view-mode');
     
 },
 supportPopupHide: function(component, event, helper) {
        event.preventDefault();  
     var form_poupup = component.find('from-popup-case');
     $A.util.removeClass(form_poupup, 'view-mode');
     
 },
 saveCase: function(component, event, helper) {
    event.preventDefault(); // stop form submission
    var claim_id = component.find('case_claim').getElement().value;
    var description = component.find('case_description').getElement().value;
    var insurance_id= component.find('case_insurance').getElement().value;
    console.log('claim_id' + claim_id);
    console.log('description' + description);
    console.log('insurance_id' + insurance_id);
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
  showPortalUser: function(component, event, helper) {
    event.preventDefault();
    var form_poupup = component.find('portaluserdetails');
    $A.util.addClass(form_poupup, 'view-mode');
  },

  hidePortalUser: function(component, event, helper) {
    event.preventDefault();
    component.find('userfirstname').getElement().value = '';
    component.find('userlastname').getElement().value = '';
    component.find('usermobile').getElement().value = '';
    component.find('userphone').getElement().value = '';
    component.find('userbirthday').getElement().value = '';
    component.find('useremail').getElement().value = '';
    var form_poupup = component.find('portaluserdetails');
    $A.util.removeClass(form_poupup, 'view-mode');
  },

  createNewPortalUser: function(component, event, helper) {
    event.preventDefault();
    var first_name = component.find('userfirstname').getElement().value;
    var last_name = component.find('userlastname').getElement().value;
    var mobile = component.find('usermobile').getElement().value;
    var phone = component.find('userphone').getElement().value;
    var birthday = component.find('userbirthday').getElement().value;
    var email = component.find('useremail').getElement().value;
    console.log("first_name" + first_name);
    console.log("last_name:" + last_name);
    console.log("mobile:" + mobile);
    console.log("phone:" + phone);
    console.log("birthday:" + birthday);
    console.log("email:" + email);
    var action = component.get("c.createPortalUser");
    action.setParams({
        
        first_name: first_name,
        last_name: last_name,
        mobile: mobile,
        phone: phone,
        dob: new Date(birthday),
        email:email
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
          var form_poupup = component.find('portaluserdetails');
          $A.util.removeClass(form_poupup, 'view-mode');
          $A.get('e.force:refreshView').fire();
          }
      });
      $A.enqueueAction(action);
    
  }
})