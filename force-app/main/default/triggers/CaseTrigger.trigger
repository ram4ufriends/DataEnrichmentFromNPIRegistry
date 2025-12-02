trigger CaseTrigger on Case (after insert) {
    // Replace with Trigger Handler Framework pattern
    switch on Trigger.operationType {
        when AFTER_INSERT {
            CaseTriggerHandler.handleAfterInsert(Trigger.new);
        }
    }
}