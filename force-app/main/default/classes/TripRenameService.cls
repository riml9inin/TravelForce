public with sharing class TripRenameService {

    public static void setName(List<Trip__c> newTrips) {
        for (Trip__c trip : newTrips) {
            String contactName = String.isBlank(trip.Contact__c) ? 'The Contact wasn\'t selected' : trip.ContactName__c;
            String PreferredTripStart = trip.PreferredTripStart__c == null ? 'Not specified Preferred start time trip' : trip.PreferredTripStart__c.format();

            trip.Name = contactName + ' - ' + PreferredTripStart;
        }
    }
}