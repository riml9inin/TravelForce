public virtual class TripHelper {

    public static Boolean hasContactChanged(Trip__c trip, Trip__c oldTrip) {
        return oldTrip == null ? trip.Contact__c != null
                : trip.Contact__c != oldTrip.Contact__c;
    }

    public static Boolean hasPreferredTripStartChanged(Trip__c trip, Trip__c oldTrip) {
        return oldTrip == null ? trip.PreferredTripStart__c != null
                : trip.PreferredTripStart__c != oldTrip.PreferredTripStart__c;
    }

    public static Boolean hasFlightChanged(Trip__c trip, Trip__c oldTrip) {
        return oldTrip == null ? trip.Flight__c != null
                : trip.Flight__c != oldTrip.Flight__c;
    }
}