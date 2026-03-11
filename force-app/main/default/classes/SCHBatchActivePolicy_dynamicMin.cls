global class SCHBatchActivePolicy_dynamicMin  implements Schedulable {
    public integer minutes;
    global SCHBatchActivePolicy_dynamicMin(integer minutes){
        this.minutes = minutes;
    }
    
    global void execute(SchedulableContext sc) {
        Database.executeBatch(new BatchActivePolicy_dynamicMin(minutes)); 
    }
}