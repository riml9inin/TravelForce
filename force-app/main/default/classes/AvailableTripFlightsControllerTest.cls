@IsTest
private with sharing class AvailableTripFlightsControllerTest {

    @TestSetup
    private static void setup() {
        List<Flight__c> flights = new List<Flight__c>{
                new Flight__c(Start__c = Date.today().addDays(2)),
                new Flight__c(Start__c = Date.today().addDays(2))
        };
        insert flights;

        Contact contact = new Contact(
                LastName = 'Contact', FirstName = 'Test'
        );
        insert contact;

        List<Ticket__c> tickets = new List<Ticket__c>{
                new Ticket__c(Flight__c = flights[0].Id),
                new Ticket__c(Flight__c = flights[1].Id, Contact__c = contact.Id)
        };
        insert tickets;
    }

    @IsTest
    private static void testGetAvailableFlights() {
        System.debug([SELECT Start__c FROM Flight__c]);
        List<Flight__c> flights = AvailableTripFlightsController.getAvailableFlights(Date.today().addDays(2));
        Assert.areEqual(1, flights.size());
    }
}