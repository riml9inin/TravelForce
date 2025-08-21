public with sharing class SyncBookedTicketBatch implements Database.Batchable<SObject>, Database.AllowsCallouts {

    private Set<Id> ticketIds;

    public SyncBookedTicketBatch(Set<Id> ticketIds) {
        this.ticketIds = ticketIds;
    }

    public Database.QueryLocator start(Database.BatchableContext bContext) {
        return Database.getQueryLocator([
                SELECT Id, Name, ContactName__c
                FROM Ticket__c
                WHERE Id IN :this.ticketIds
        ]);
    }

    /**
     * I take only one record from the array, as specified in the API documentation.
     * During testing, it was verified that the API can also handle an array of records,
     * but to comply with the requirements, only a single record is used.
     */
    public void execute(Database.BatchableContext bContext, List<Ticket__c> tickets) {
        Ticket__c ticket = tickets[0];
        Booking booking = new Booking(ticket);

        try {
            HttpRequest request = new HttpRequest();
            request.setMethod('POST');
            request.setEndpoint('callout:TicketAPI/');
            request.setHeader('Content-Type', 'application/json');
            request.setBody(JSON.serialize(booking));
            request.setTimeout(120000);

            Http http = new Http();
            HttpResponse response = http.send(request);

            if (response.getStatusCode() == 201) {
                ticket.Synchronized__c = true;
            } else {
                ticket.NeedSynchronization__c = true;
                ticket.Response__c = response.getStatusCode() + '\n' + response.getBody();
            }
        } catch (Exception ex) {
            ticket.NeedSynchronization__c = true;
            ticket.Response__c = ex.getMessage();
        } finally {
            update tickets;
        }
    }

    public void finish(Database.BatchableContext bContext) {}

    public class Booking {
        String ticketnumber;
        String contact;

        public Booking(Ticket__c ticket) {
            this.ticketnumber = ticket.Name;
            this.contact = ticket.ContactName__c;
        }
    }
}