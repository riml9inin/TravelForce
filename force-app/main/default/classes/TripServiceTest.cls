@IsTest
private class TripServiceTest {

    @TestSetup
    private static void setup() {
        Flight__c flight = new Flight__c(
                Start__c = Date.today().addDays(1)
        );
        insert flight;

        Contact contact = new Contact(
                LastName = 'Contact', FirstName = 'Test_1'
        );
        insert contact;
    }

    private static void getData() {
        Contact contact = [SELECT Id FROM Contact LIMIT 1];
        Flight__c flight = [SELECT Id FROM Flight__c LIMIT 1];

        insert new Trip__c(
                Contact__c = contact.Id,
                Flight__c = flight.Id,
                PreferredTripStart__c = Date.today().addDays(1)
        );
    }

    @IsTest
    private static void testHandleBeforeInsert() {
        getData();
        List<Trip__c> trips = [SELECT Name FROM Trip__c];

        Assert.isFalse(trips.isEmpty());
        Assert.isTrue(String.isNotBlank(trips[0].Name));
    }

    @IsTest
    private static void testHandleBeforeUpdate() {
        getData();

        Trip__c trip = [SELECT Name FROM Trip__c];

        Contact contact = new Contact(
                LastName = 'Contact', FirstName = 'Test_2'
        );
        insert contact;

        Test.startTest();
        trip.Contact__c = contact.Id;
        update trip;
        Test.stopTest();
    }

    @IsTest
    private static void testHandleAfterUpdate() {
        getData();

        Flight__c flight = new Flight__c(
                Start__c = Date.today().addDays(1)
        );
        insert flight;

        List<Ticket__c> tickets = new List<Ticket__c>{
                new Ticket__c(Flight__c = flight.Id),
                new Ticket__c(Flight__c = flight.Id)
        };
        insert tickets;

        Trip__c trip = [SELECT Name FROM Trip__c];

        Test.startTest();
        trip.Flight__c = flight.Id;
        update trip;
        Test.stopTest();

        Assert.isFalse([SELECT Id FROM Ticket__c WHERE Contact__c != NULL].isEmpty());
    }
}