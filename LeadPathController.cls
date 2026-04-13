public with sharing class LeadPathController {
    
    @AuraEnabled(cacheable=true)
    public static List<String> getDependentFields(String statusValue, String subStatusValue, String category) {
        try {
            Lead_Sub_Status__mdt record = [
                SELECT Dependent_Field_Names__c
                FROM Lead_Sub_Status__mdt 
                WHERE Status__c = :statusValue AND Sub_Status_Name__c = :subStatusValue AND Category__c = :category
                LIMIT 1
            ];
            if (record != null && String.isNotBlank(record.Dependent_Field_Names__c)) {
                return record.Dependent_Field_Names__c.split(',');
            }
        } catch (Exception e) {
            System.debug('Error fetching dependent fields: ' + e.getMessage());
        }
        return new List<String>();
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getRequiredFields(String statusValue, String subStatusValue, String category) {
        try {
            Lead_Sub_Status__mdt record = [
                SELECT Required_Fields__c
                FROM Lead_Sub_Status__mdt 
                WHERE Status__c = :statusValue AND Sub_Status_Name__c = :subStatusValue AND Category__c = :category
                LIMIT 1
            ];
            if (record != null && String.isNotBlank(record.Required_Fields__c)) {
                return record.Required_Fields__c.split(',');
            }
        } catch (Exception e) {
            System.debug('Error fetching required fields: ' + e.getMessage());
        }
        return new List<String>();
    }

    @AuraEnabled
    public static String updateLeadStatus(Id recordId, String status, String subStatus,String obj) {
        try {
            system.debug('recordId'+recordId);
            system.debug('status'+status);
            system.debug('subStatus'+subStatus);
            system.debug('obj'+obj);
            if(obj == 'Account'){
                Account Acc = [SELECT Id, Account_Stage__c, Sub_Status__c FROM Account WHERE Id = :recordId LIMIT 1];
                if (status != null) {
                    Acc.Account_Stage__c = status;
                }
                if (subStatus != null) {
                    Acc.Sub_Status__c = subStatus;
                }
                update Acc;
            }else if(obj == 'Lead'){
                Lead lead = [SELECT Id, Status, Sub_Status__c FROM Lead WHERE Id = :recordId LIMIT 1];
                if (status != null) {
                    lead.Status = status;
                }
                if (subStatus != null) {
                    lead.Sub_Status__c = subStatus;
                }
                update lead;
            }else if(obj == 'Opportunity'){
                Opportunity opp = [SELECT Id, StageName, OpportunitySubStage__c FROM Opportunity WHERE Id = :recordId LIMIT 1];
                if (status != null) {
                    opp.StageName = status;
                }
                if (subStatus != null) {
                    opp.OpportunitySubStage__c = subStatus;
                }
                update opp;
            }
            
            return 'Success';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<PicklistValueInfo> getLeadCategoryValue() {
        List<PicklistValueInfo> leadRecord = [SELECT Value, Label FROM PicklistValueInfo WHERE EntityParticle.EntityDefinition.QualifiedApiName = 'Lead' and isActive = true AND DurableId like '%Lead.Category__c%' LIMIT 1000];

        return leadRecord;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Lead_Sub_Status__mdt> getLeadSubStatusValue (String obj) {
        List<Lead_Sub_Status__mdt> subStatus = [SELECT Sub_Status_Name__c,Status__c,Category__c,Order_By__c FROM Lead_Sub_Status__mdt where Object__c =: obj ORDER BY Order_By__c];
        return subStatus;
    }


    @AuraEnabled(cacheable=true)
    public static List<Lead_Status__mdt> getLeadStatusValue(String obj) {
        List<Lead_Status__mdt> records = [
            SELECT Status_Name__c,Category__c,Order__c
            FROM Lead_Status__mdt where ObjectApiName__c =: obj AND Order__c != null ORDER BY Order__c
        ];

        return records;
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, String> getLeadStatusInfo(Id recordId,String obj) {
        system.debug('obj'+obj);
        Map<String, String> statusInfo = new Map<String, String>();
        if(obj == 'Lead'){
            Lead leadRecord = [SELECT Status, Sub_Status__c, Category__c FROM Lead WHERE Id =: recordId LIMIT 1];
            statusInfo.put('Status', leadRecord.Status);
            statusInfo.put('SubStatus', leadRecord.Sub_Status__c);
            statusInfo.put('Category', leadRecord.Category__c);
        }else if(obj == 'Account'){
            Account AccountRecord = [SELECT Account_Stage__c, Sub_Status__c,Category__c FROM Account WHERE Id =: recordId LIMIT 1];
            statusInfo.put('Status', AccountRecord.Account_Stage__c);
            statusInfo.put('SubStatus', AccountRecord.Sub_Status__c);
            statusInfo.put('Category', AccountRecord.Category__c);
        }else if(obj == 'Opportunity'){
            Opportunity oppRecord = [SELECT StageName,OpportunitySubStage__c,Category__c FROM Opportunity WHERE Id =: recordId LIMIT 1];
            
            statusInfo.put('Status', oppRecord.StageName);
            statusInfo.put('SubStatus', oppRecord.OpportunitySubStage__c);
            statusInfo.put('Category', oppRecord.Category__c);
        }
        system.debug('obj'+statusInfo);
        return statusInfo;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getSubStatusOptions(String statusValue, String category) {
        List<String> subStatusList = new List<String>();
        List<Lead_Path_Config__mdt> records = [
            SELECT Sub_Status__c 
            FROM Lead_Path_Config__mdt 
            WHERE Stage_Name__c = :statusValue AND Category__c = :category
        ];
        
        for (Lead_Path_Config__mdt record : records) {
            if (String.isNotBlank(record.Sub_Status__c)) {
                subStatusList.add(record.Sub_Status__c);
            }
        }
        return subStatusList;
    }

}