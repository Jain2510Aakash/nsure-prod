/*****
* Created by Aakash Jain[04-12-2025]
* Test Class: SCHBatchPremiumFieldsCalc_Test
* Description: Schedule BatchPremiumFieldsCalc to run daily
* Referenced From : 
* Change log
*
* Author            Date            Description
* ==============================================================================================================================================================
****************************************************/

public class SCHBatchPremiumFieldsCalc  implements Schedulable {
    
    public void execute(SchedulableContext sc) {
        database.executebatch(new BatchPremiumFieldsCalc(),200);   
    }
}