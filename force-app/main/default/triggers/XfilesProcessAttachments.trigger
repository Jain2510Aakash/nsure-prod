trigger XfilesProcessAttachments on Attachment (after insert) {
    Map<String,List<String>> objNameVsIdMap = new Map<String,List<String>>();
    Map<String,String> keyPrefixVsObjNameMap = new Map<String,String>{'001'=>'Account','0Zk'=>'Claim','500'=>'Case','0YT'=>'InsurancePolicy','006'=>'Opportunity'};
    // Add or remove object(s) as per requirements
        
        for(Attachment att : trigger.new){
            String objPrefix = String.valueOf(att.ParentId).substring(0,3);
            if(keyPrefixVsObjNameMap.containsKey(objPrefix)
               && att.BodyLength > 200
               && att.BodyLength < 6000000)
            {
                if(!objNameVsIdMap.containsKey(keyPrefixVsObjNameMap.get(objPrefix))){
                    objNameVsIdMap.put(keyPrefixVsObjNameMap.get(objPrefix),new
                                       
                                       List<String>());
                    
                }
                objNameVsIdMap.get(keyPrefixVsObjNameMap.get(objPrefix)).add(att.Id);
            }
        }
    if(!objNameVsIdMap.isEmpty()){
        for(String objName : objNameVsIdMap.keySet()){
            if(String.isNotBlank(objName)){
                if(!test.isRunningTest()){   XFILES.XfilesExportController.invokeExportBatchJob(objName, objNameVsIdMap.get(objName)); }
            }
        }
    }
}