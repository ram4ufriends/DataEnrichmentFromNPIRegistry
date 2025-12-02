public with sharing class CaseTriggerHandler {

    public static void handleAfterInsert(List<Case> newCases) {
        List<Case> casesWithNPINumber = new List<Case>();
        for (Case caseRecord : newCases) {
            if (caseRecord.NPI_Number__c != null) {
                casesWithNPINumber.add(caseRecord);
            }
        }
        if (!casesWithNPINumber.isEmpty()) {
            // Can change to batch to process each case to avoid possible timeouts with NPI Service
            System.enqueueJob(new CaseEnrichmentQueueable(casesWithNPINumber));
        }
    }
}