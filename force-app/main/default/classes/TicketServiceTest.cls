@IsTest
private class TicketServiceTest {

    @TestSetup
    private static void setup() {
        Flight__c flight = new Flight__c(Start__c = Date.today().addDays(1));
        insert flight;

        Contact contact = new Contact(LastName = 'Contact', FirstName = 'Test_1');
        insert contact;

        Ticket__c ticket = new Ticket__c(Flight__c = flight.Id);
        insert ticket;
    }

    @IsTest
    private static void testHandleAfterUpdate() {
        Test.setMock(HttpCalloutMock.class, new Mock().setStatusCode(201).setBody('success'));

        Contact contact = [SELECT Id FROM Contact LIMIT 1];
        Ticket__c ticket = [SELECT Id FROM Ticket__c LIMIT 1];

        ticket.Contact__c = contact.Id;

        Test.startTest();
        update ticket;
        Test.stopTest();

        Ticket__c ticketAfterUpd = [SELECT Synchronized__c FROM Ticket__c WHERE Id = :ticket.Id LIMIT 1];
        Assert.isTrue(ticketAfterUpd.Synchronized__c);
    }
}