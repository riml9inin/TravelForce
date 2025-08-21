@IsTest
private class TripHelperTest {
    @IsTest
    private static void testHasContactChanged() {
        Trip__c newTrip = new Trip__c(Contact__c = null);
        Trip__c oldTrip = new Trip__c(Contact__c = '003000000000000001');

        Assert.areEqual(true, TripHelper.hasContactChanged(newTrip, oldTrip));
    }

    @IsTest
    private static void testHasPreferredTripStartChanged() {
        Trip__c newTrip = new Trip__c(PreferredTripStart__c = Date.today());
        Trip__c oldTrip = new Trip__c(PreferredTripStart__c = Date.today().addDays(1));

        Assert.areEqual(true, TripHelper.hasPreferredTripStartChanged(newTrip, oldTrip));
    }

    @IsTest
    private static void testHasFlightChanged() {
        Trip__c newTrip = new Trip__c(Flight__c = null);
        Trip__c oldTrip = new Trip__c(Flight__c = 'a01000000000000001');

        Assert.areEqual(true, TripHelper.hasFlightChanged(newTrip, oldTrip));
    }
}