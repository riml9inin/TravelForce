@IsTest
private class TripHandlerTest {
    @TestSetup
    private static void setup() {
        List<Flight__c> flights = new List<Flight__c>{
                new Flight__c(Start__c = Date.today().addDays(1)),
                new Flight__c(Start__c = Date.today().addDays(2)),
                new Flight__c(Start__c = Date.today().addDays(3))
        };
        insert flights;

        List<Contact> contacts = new List<Contact>{
                new Contact(LastName = 'Contact', FirstName = 'Test_1'),
                new Contact(LastName = 'Contact', FirstName = 'Test_2')
        };
        insert contacts;

        List<Ticket__c> tickets = new List<Ticket__c>{
                new Ticket__c(Flight__c = flights[0].Id),
                new Ticket__c(Flight__c = flights[0].Id),
                new Ticket__c(Flight__c = flights[1].Id),
                new Ticket__c(Flight__c = flights[1].Id, Contact__c = contacts[0].Id),
                new Ticket__c(Flight__c = flights[2].Id, Contact__c = contacts[1].Id),
                new Ticket__c(Flight__c = flights[2].Id, Contact__c = contacts[1].Id)
        };
        insert tickets;

        insert new Trip__c(
                Contact__c = contacts[1].Id,
                Flight__c = flights[1].Id,
                PreferredTripStart__c = Date.today().addDays(1)
        );
    }

    @IsTest
    static void testBeforeInsert() {
        Contact contact = [SELECT Id FROM Contact LIMIT 1];

        List<Trip__c> newTrips = new List<Trip__c>{
                new Trip__c(PreferredTripStart__c = Date.today(), Contact__c = contact.Id),
                new Trip__c(PreferredTripStart__c = Date.today().addDays(1), Contact__c = contact.Id)
        };

        Test.startTest();
        TripHandler handler = new TripHandler();
        handler.newTrips = newTrips;
        handler.beforeInsert();
        Test.stopTest();

        Assert.isTrue(newTrips[0].Name != null);
        Assert.isTrue(newTrips[1].Name != null);
    }

    @IsTest
    static void testBeforeUpdate() {
        List<Trip__c> trips = [
                SELECT Name, Contact__c, ContactName__c, PreferredTripStart__c FROM Trip__c LIMIT 1
        ];
        Map<Id, Trip__c> oldMap = new Map<Id, Trip__c>();

        for (Trip__c trip : trips) {
            oldMap.put(trip.Id, trip.clone(true));
        }

        for (Trip__c trip : trips) {
            trip.PreferredTripStart__c = trip.PreferredTripStart__c.addDays(10);
        }

        Test.startTest();
        TripHandler handler = new TripHandler();
        handler.newTrips = trips;
        handler.oldTripMap = oldMap;
        handler.beforeUpdate();
        Test.stopTest();

        for (Trip__c trip : trips) {
            Assert.isTrue(trip.Name.contains(String.valueOf(trip.PreferredTripStart__c.month())));
            Assert.isTrue(trip.Name != oldMap.get(trip.Id).Name);
        }
    }

    @IsTest
    private static void testAfterUpdate() {
        List<Trip__c> trips = [
                SELECT Name, Flight__c, Contact__c, ContactName__c, PreferredTripStart__c FROM Trip__c LIMIT 1
        ];
        Map<Id, Trip__c> oldMap = new Map<Id, Trip__c>();

        for (Trip__c trip : trips) {
            oldMap.put(trip.Id, trip.clone(true));
        }

        trips[0].Flight__c = [SELECT Id FROM Flight__c WHERE DAY_ONLY(Start__c) = :Date.today().addDays(3)][0].Id;

        Test.startTest();
        TripHandler handler = new TripHandler();
        handler.newTrips = trips;
        handler.oldTripMap = oldMap;
        handler.afterUpdate();
        Test.stopTest();

    }
}