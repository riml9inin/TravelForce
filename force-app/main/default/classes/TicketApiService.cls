public with sharing class TicketApiService {

    public static void sendBooking(List<Ticket__c> tickets) {
        Set<Id> ticketIds = new Set<Id>();

        for (Ticket__c ticket : tickets) {
            ticketIds.add(ticket.Id);
        }

        Database.executeBatch(new SyncBookedTicketBatch(ticketIds), 1);
    }
}