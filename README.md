**Overview**

This feature automatically enriches Case and Account records using the public NPI Registry API when a Case is created via Web-to-Case with an NPI number.
Reduces manual work for customer service reps by auto-populating organization and address details, associating the correct Account, and standardizing provider name information.

**How It Works**

1.  A customer submits a Web-to-Case form that includes: Name, Email, NPI Number, Problem description
2.  When the Case is created in Salesforce:
    *  An after insert trigger identifies Cases with a non-blank NPI number.
    *  For each such Case, the system calls the NPI Registry API (asynchronous callout).
    * The response is parsed and used to:
      * Upsert an Account (by NPI) with:
        * Name (organization name or provider full name).
        * Billing Address from the Primary Practice Location.
    * Associate the Account to the Case.
    * Populate Case Web Name with the provider’s first and last name (if available).
    * If any errors occur (invalid NPI, no results, HTTP failure, etc.), an API Error Log record is created and the Case creation is not blocked.
