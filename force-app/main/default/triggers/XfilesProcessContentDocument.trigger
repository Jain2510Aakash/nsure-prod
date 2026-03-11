trigger XfilesProcessContentDocument on ContentDocumentLink (after insert) {
    Map<Id,String> contentDocumentIdVsLinkId = new Map<Id,String>();
    Map<String,List<String>> objNameVsIdMap = new Map<String,List<String>>();
    Map<String,String> keyPrefixVsObjNameMap = new Map<String,String>{'001'=>'Account','0Zk'=>'Claim','500'=>'Case','0YT'=>'InsurancePolicy','006'=>'Opportunity'};
        // Add or remove object(s) as per requirements
        
        for(ContentDocumentLink cdl : trigger.new){
            if(keyPrefixVsObjNameMap.containsKey(String.valueOf(cdl.LinkedEntityId).substring(0,3)
                                                 
                                                )){
                                                    
                                                    contentDocumentIdVsLinkId.put(cdl.ContentDocumentId,cdl.LinkedEntityId);
                                                    
                                                }
            
        }
    Set<Id> contentDocumentIdSet = contentDocumentIdVsLinkId.keySet();
    if(!contentDocumentIdSet.isEmpty()){
        for(ContentDocumentLink cdl :[SELECT Id, ContentDocumentId, LinkedEntityId,
                                      ContentDocument.ContentSize, ContentDocument.FileType
                                      FROM ContentDocumentLink
                                      WHERE ContentDocumentId IN
                                      :contentDocumentIdSet])
            
        {
            String objPrefix = String.valueOf(cdl.LinkedEntityId).substring(0,3);
            if(!keyPrefixVsObjNameMap.containsKey(objPrefix)
               || cdl.ContentDocument.ContentSize < 200
               || cdl.ContentDocument.ContentSize > 6000000
               || cdl.ContentDocument.FileType == 'SNOTE')
            {
                continue;
            }
            if(!objNameVsIdMap.containsKey(keyPrefixVsObjNameMap.get(objPrefix)) ){
                objNameVsIdMap.put(keyPrefixVsObjNameMap.get(objPrefix),new
                                   
                                   List<String>());
                
            }
            objNameVsIdMap.get(keyPrefixVsObjNameMap.get(objPrefix)).add(cdl.Id);
        }
        if(!objNameVsIdMap.isEmpty()){
            for(String objName :objNameVsIdMap.keySet()){
                if(String.isNotBlank(objName)){
                    if(!test.isRunningTest()){  XFILES.XfilesExportController.invokeExportBatchJob(objName, objNameVsIdMap.get(objName)); }
                }
            }
        }
    }
}