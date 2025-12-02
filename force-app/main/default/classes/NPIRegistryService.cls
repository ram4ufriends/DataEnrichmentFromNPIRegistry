public class NPIRegistryService {

    // Use a custom metadata type to store the endpoint
    static final String NPI_REGISTRY_ENDPOINT = 'https://npiregistry.cms.hhs.gov/api/?version=2.1&number=';
    static final String API_NAME = 'NPIRegistry';
    
    public static NPIRegistryResponse getNPIRegistryInfo(String npiNumber) {
        if (!validateNPINumber(npiNumber)) {
            return null;
        }
        HttpRequest req = new HttpRequest();
        String endpoint = NPI_REGISTRY_ENDPOINT + npiNumber; 
        req.setEndpoint(endpoint);
        req.setMethod('GET');

        try {
            Http http = new Http();
            // Ideal to have a BaseCalloutService framework that handles all the outgoing calls from the application
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                NPIRegistryResponse response = (NPIRegistryResponse)JSON.deserialize(res.getBody(), NPIRegistryResponse.class);
                if (response.results != null && !response.results.isEmpty()) {
                    return response;
                } else {
                    logError('No results found for NPI Number: ' + npiNumber, res.getBody());
                }
            } else {
                logError('NPI call failed for ' + npiNumber + ': ' + res.getStatusCode(), res.getBody());
            }
        } catch (Exception e) {
            logError('Unexpected error during NPI call for ' + npiNumber + ': ' + e.getMessage(), e.getStackTraceString());
        }
        return null;
    }

    private static Boolean validateNPINumber(String npiNumber) {
        if (npiNumber == null) {
            logError('Invalid NPI Number provided: ' + npiNumber, null);
            return false;
        }
        return true;
    }

    private static void logError(String message, String details) {
        LoggingService.logAPIError(API_NAME, message, details);
    }

    public class NPIRegistryResponse {
        public List<NPIResult> results;

        // Below methods encapsulate the response fields to make it easier to use in the calling class
        public String getOrganizationName() {
            return results[0].basic?.organization_name;
        }

        public String getAuthorizedOfficialName() {
            return results[0].basic?.authorized_official_first_name + ' ' + results[0].basic?.authorized_official_last_name;
        }

        public NPIAddress getPrimaryPracticeLocation() {
            // Should we look through addresses or practiceLocations? As practiceLocations is empty most of the times, I have used addresses
            for (NPIAddress address : results[0].addresses) {
                if ('LOCATION' == address.address_purpose) {
                    return address;
                }
            }
            return null;
        }
    }

    public class NPIResult {
        public NPIBasic basic;
        public List<NPIAddress> addresses;
    }

    public class NPIBasic {
        public String authorized_official_first_name;
        public String authorized_official_last_name;
        public String organization_name;
    }

    public class NPIAddress {
        public String address_1;
        public String address_2;
        public String city;
        public String state;
        public String postal_code;
        public String country_code;
        public String country_name;
        public String address_purpose;
    }
}