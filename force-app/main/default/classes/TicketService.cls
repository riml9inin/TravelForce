public with sharing class TicketService extends TicketHelper {

    public static void handleAfterUpdate(List<Ticket__c> newTickets, Map<Id, Ticket__c> oldTicketMap) {
        List<Ticket__c> tickets = new List<Ticket__c>();

        for (Ticket__c newTicket : newTickets) {
            Ticket__c oldTicket = oldTicketMap.get(newTicket.Id);

            if (hasContactChanged(newTicket, oldTicket)) {
                tickets.add(newTicket);
            }
        }

        if (!tickets.isEmpty()) {
            TicketApiService.sendBooking(tickets);
        }
    }
}