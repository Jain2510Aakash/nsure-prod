({
    doInit: function(component, event, helper) {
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
      showPortalUser: function(component, event, helper) {
        event.preventDefault();
        var form_poupup = component.find('portaluserdetails');
        $A.util.addClass(form_poupup, 'view-mode');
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
      updateAccount: function(component, event, helper) {
        event.preventDefault();
        var accountDOB = component.find('account_dob').getElement().value;
       //$A var account_email = component.find('account_email').getElement().value;
        var accountAddress = component.find('account_address').getElement().value;
        var accountBusiness = component.find('account_business').getElement().value;
        var accountEntityName = component.find('account_entity_name').getElement().value;
        var contactId = component.get("v.default_contact.Id");
        var accountId = component.get("v.default_contact.AccountId");
        console.log("account_dob" + accountDOB);
        //console.log("account_email" + account_email);
        console.log("account_address" + accountAddress);
        console.log("account_business" + accountBusiness);
        console.log("account_entity_name" + accountEntityName);
        console.log("contact_id" + contactId);
        console.log("account_id" + accountId);
        var account_action = component.get("c.updateCurrentUserAccount");
        console.log("-------------");
        account_action.setParams({
            
            account_dob: new Date(accountDOB),
            account_address: accountAddress,
            account_business: accountBusiness,
            account_entity_name: accountEntityName,
            contact_id: contactId,
            account_id: accountId            
        });

        account_action.setCallback(this, function(a) {
            console.log('--------------');
            var state = a.getState(); 
            if(state == "SUCCESS"){
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                    "message": "Record is successfully updated",
                    "type": "success"
                });
                toastEvent.fire();
                $A.get('e.force:refreshView').fire();
              }
              else
              {
                console.log('state:' + state);
              }
          });
          $A.enqueueAction(account_action);
        
      }
})