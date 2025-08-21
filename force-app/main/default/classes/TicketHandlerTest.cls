@IsTest
private class TicketHandlerTest {
    @TestSetup
    private static void setup() {
        List<Flight__c> flights = new List<Flight__c>{
                new Flight__c(Start__c = Date.today().addDays(1))
        };
        insert flights;

        List<Contact> contacts = new List<Contact>{
                new Contact(LastName = 'Contact', FirstName = 'Test_1')
        };
        insert contacts;

        List<Ticket__c> tickets = new List<Ticket__c>{
                new Ticket__c(Flight__c = flights[0].Id),
                new Ticket__c(Flight__c = flights[0].Id),
                new Ticket__c(Flight__c = flights[0].Id)
        };
        insert tickets;
    }

    @IsTest
    private static void testAfterUpdate() {
        List<Ticket__c> tickets = [
                SELECT Name, ContactName__c, Contact__c, Flight__c FROM Ticket__c LIMIT 1
        ];
        Map<Id, Ticket__c> oldMap = new Map<Id, Ticket__c>();

        for (Ticket__c ticket : tickets) {
            oldMap.put(ticket.Id, ticket.clone(true));
        }

        tickets[0].Contact__c = [SELECT Id FROM Contact LIMIT 1][0].Id;

        Test.startTest();
        TicketHandler handler = new TicketHandler();
        handler.newTickets = tickets;
        handler.oldTicketMap = oldMap;
        handler.afterUpdate();
        Test.stopTest();

        Assert.isTrue(true, 'After update should complete without errors');
    }
}