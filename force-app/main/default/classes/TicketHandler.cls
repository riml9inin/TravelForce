public with sharing class TicketHandler extends TriggerHandler {
    @TestVisible private static Boolean isAfterUpdateProcessing = false;

    @TestVisible private List<Ticket__c> newTickets;
    @TestVisible private Map<Id, Ticket__c> oldTicketMap;

    public TicketHandler() {
        newTickets = (List<Ticket__c>) Trigger.new;
        oldTicketMap = (Map<Id, Ticket__c>) Trigger.oldMap;
    }

    public override void afterUpdate() {
        if (isAfterUpdateProcessing) return;

        try {
            isAfterUpdateProcessing = true;
            TicketService.handleAfterUpdate(newTickets, oldTicketMap);
        } finally {
            isAfterUpdateProcessing = false;
        }
    }
}