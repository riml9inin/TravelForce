@IsTest
private class SyncBookedTicketBatchTest {

    @TestSetup
    private static void setup() {
        Flight__c flight = new Flight__c(Start__c = Date.today().addDays(1));
        insert flight;

        Contact contact = new Contact(LastName = 'Contact', FirstName = 'Test_1');
        insert contact;

        List<Ticket__c> tickets = new List<Ticket__c>{
                new Ticket__c(Flight__c = flight.Id, Contact__c = contact.Id),
                new Ticket__c(Flight__c = flight.Id, Contact__c = contact.Id),
                new Ticket__c(Flight__c = flight.Id, Contact__c = contact.Id)
        };
        insert tickets;
    }

    @IsTest
    private static void positive_test() {
        Test.setMock(HttpCalloutMock.class, new Mock().setStatusCode(201).setBody('success'));

        Map<Id, Ticket__c> ticketMaps = new Map<Id, Ticket__c>([SELECT Id FROM Ticket__c LIMIT 1]);

        Test.startTest();
        Database.executeBatch(new SyncBookedTicketBatch(ticketMaps.keySet()), 1);
        Test.stopTest();

        for (Ticket__c ticket : [SELECT Synchronized__c FROM Ticket__c WHERE Id = :ticketMaps.keySet()]) {
            Assert.isTrue(ticket.Synchronized__c);
        }
    }

    @IsTest
    private static void negative_test() {
        Test.setMock(HttpCalloutMock.class, new Mock().setStatusCode(400).setBody('error'));

        Map<Id, Ticket__c> ticketMaps = new Map<Id, Ticket__c>([SELECT Id FROM Ticket__c LIMIT 1]);

        Test.startTest();
        Database.executeBatch(new SyncBookedTicketBatch(ticketMaps.keySet()), 1);
        Test.stopTest();

        for (Ticket__c ticket : [SELECT Response__c, NeedSynchronization__c FROM Ticket__c  WHERE Id = :ticketMaps.keySet()]) {
            Assert.isTrue(ticket.NeedSynchronization__c);
            Assert.isTrue(ticket.Response__c != null);
        }
    }
}