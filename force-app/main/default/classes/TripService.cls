public with sharing class TripService extends TripHelper {

    public static void handleBeforeInsert(List<Trip__c> newTrips) {
        TripRenameService.setName(newTrips);
    }

    public static void handleBeforeUpdate(List<Trip__c> newTrips, Map<Id, Trip__c> oldTripMap) {
        List<Trip__c> trips = new List<Trip__c>();

        for (Trip__c newTrip : newTrips) {
            Trip__c oldTrip = oldTripMap.get(newTrip.Id);

            if (hasContactChanged(newTrip, oldTrip) || hasPreferredTripStartChanged(newTrip, oldTrip)) {
                trips.add(newTrip);
            }
        }

        if (!trips.isEmpty()) {
            TripRenameService.setName(trips);
        }
    }

    public static void handleAfterUpdate(List<Trip__c> newTrips, Map<Id, Trip__c> oldTripMap) {
        List<Trip__c> trips = new List<Trip__c>();

        for (Trip__c newTrip : newTrips) {
            Trip__c oldTrip = oldTripMap.get(newTrip.Id);

            if (hasContactChanged(newTrip, oldTrip) || hasFlightChanged(newTrip, oldTrip)) {
                trips.add(newTrip);
            }
        }

        if (!trips.isEmpty()) {
            TripBookingService.reassignFlight(trips, oldTripMap);
        }
    }
}