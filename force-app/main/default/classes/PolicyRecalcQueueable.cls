/*****
* Created by Aakash Jain[17-12-25]
* Test Class: PolicyRecalcQueueable_Test
* Description: 
* Referenced From : 
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
* Aakash Jain		17-12-25		Included EffectiveFromDate

*/

public class PolicyRecalcQueueable implements Queueable {

    private Set<Id> policyIds;

    public PolicyRecalcQueueable(Set<Id> policyIds) {
        this.policyIds = policyIds;
    }

    public void execute(QueueableContext qc) {
        PolicyEvaluationService.evaluatePolicies(policyIds);
    }
}