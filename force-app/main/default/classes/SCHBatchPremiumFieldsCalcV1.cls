global class SCHBatchPremiumFieldsCalcV1  implements Schedulable {
    public integer minutes;
    global SCHBatchPremiumFieldsCalcV1(integer minutes){
        this.minutes = minutes;
    }
    
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new BatchPremiumFieldsCalcV1(minutes)); 
    }
}