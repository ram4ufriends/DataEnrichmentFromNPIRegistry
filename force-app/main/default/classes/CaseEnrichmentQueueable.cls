public with sharing class CaseEnrichmentQueueable implements Queueable, Database.AllowsCallouts {
    List<Case> inputCases;
    List<Case> casesToUpdate = new List<Case>();
    Map<String, Account> accountsToUpsert = new Map<String, Account>();

    public CaseEnrichmentQueueable(List<Case> cases) {
        this.inputCases = cases;
    }
    
    public void execute(QueueableContext context) {
        for (Case caseRecord : inputCases) {
            enrichFromNPIService(caseRecord);
        }
        // Bulkify the DMLs outside for loop
        Database.upsert(accountsToUpsert.values(), Account.NPI_Number__c);
        Database.update(casesToUpdate);
        // Grab SaveResults from the above two statements and log the failures
    }

    public void enrichFromNPIService(Case caseRecord) {
        NPIRegistryService.NPIRegistryResponse npiResponse = NPIRegistryService.getNPIRegistryInfo(caseRecord.NPI_Number__c);
        if (npiResponse == null) {
            return; // Return in case of an issue with NPI Service. Error is logged already in the Service class
        }
        buildAccountRecord(caseRecord, npiResponse);
        populateCaseRecord(caseRecord, npiResponse);
    }

    // Build Account record from NPI Service response
    private void buildAccountRecord(Case caseRecord, NPIRegistryService.NPIRegistryResponse npiResponse) {
        Account accountRecord = new Account();
        accountRecord.NPI_Number__c = caseRecord.NPI_Number__c;
        accountRecord.Name = npiResponse.getOrganizationName();

        NPIRegistryService.NPIAddress npiAddress = npiResponse.getPrimaryPracticeLocation();
        if (npiAddress != null) {
            accountRecord.BillingStreet = (String.isNotBlank(npiAddress.address_1) ? npiAddress.address_1 : '') + 
                                            (String.isNotBlank(npiAddress.address_2) ? '\n' + npiAddress.address_2 : '');
            accountRecord.BillingCity = npiAddress.city;
            accountRecord.BillingState = npiAddress.state;
            accountRecord.BillingPostalCode = npiAddress.postal_code;
            accountRecord.BillingCountry = npiAddress.country_name;
        }
        // Maintain as a map to avoid duplicate accounts when multiple cases on the same account are inserted at the same time
        accountsToUpsert.put(accountRecord.NPI_Number__c, accountRecord);
    }

    // Enrich Case record from NPI Service Response
    private void populateCaseRecord(Case caseRecord, NPIRegistryService.NPIRegistryResponse npiResponse) {
        Case caseToUpdate = new Case(Id = caseRecord.Id);
        // Account record is not yet inserted as we bulkified the DML statements, so use external id to populate AccountId on Case
        caseToUpdate.Account = new Account(NPI_Number__c = caseRecord.NPI_Number__c);
        // Use NPI Response if first_name and last_name is available, if not retain current case web name
        // I assume SuppliedName is the Web Name from the requirement, if not we can replace SuppliedName with Web_Name__c custom field
        caseToUpdate.SuppliedName = npiResponse.getAuthorizedOfficialName() ?? caseRecord.SuppliedName;
        casesToUpdate.add(caseToUpdate);
    }
}