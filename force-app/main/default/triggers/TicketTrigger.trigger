trigger TicketTrigger on Ticket__c (after update) {
    new TicketHandler().run();
}