public with sharing class LoggingService {
    
    public static void logAPIError(String apiName, String message, String details) {
        insert new API_Error_Log__c(
            API_Name__c = apiName,
            Error_Message__c = message,
            Error_Details__c = details
        );
    }
}