@IsTest
private class TicketHelperTest {
    @IsTest
    private static void testHasContactChanged() {
        Ticket__c newTicket = new Ticket__c(Contact__c = null);
        Ticket__c oldTicket = new Ticket__c(Contact__c = '003000000000000001');

        Assert.areEqual(true, TicketHelper.hasContactChanged(newTicket, oldTicket));
    }

    @IsTest
    private static void testHasFlightChanged() {
        Ticket__c newTicket = new Ticket__c(Flight__c = null);
        Ticket__c oldTicket = new Ticket__c(Flight__c = 'a01000000000000001');

        Assert.areEqual(true, TicketHelper.hasFlightChanged(newTicket, oldTicket));
    }
}