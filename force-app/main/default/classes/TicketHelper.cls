public virtual class TicketHelper {

    public static Boolean hasContactChanged(Ticket__c ticket, Ticket__c oldTicket) {
        return ticket.Contact__c != oldTicket.Contact__c;
    }

    public static Boolean hasFlightChanged(Ticket__c ticket, Ticket__c oldTicket) {
        return ticket.Flight__c != oldTicket.Flight__c;
    }
}