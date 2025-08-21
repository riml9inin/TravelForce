public with sharing class TripHandler extends TriggerHandler {
    @TestVisible private static Boolean isAfterUpdateProcessing = false;

    @TestVisible private List<Trip__c> newTrips;
    @TestVisible private Map<Id, Trip__c> oldTripMap;

    public TripHandler() {
        newTrips = (List<Trip__c>) Trigger.new;
        oldTripMap = (Map<Id, Trip__c>) Trigger.oldMap;
    }

    public override void beforeInsert() {
        TripService.handleBeforeInsert(newTrips);
    }

    public override void beforeUpdate() {
        TripService.handleBeforeUpdate(newTrips, oldTripMap);
    }

    public override void afterUpdate() {
        if (isAfterUpdateProcessing) return;

        try {
            isAfterUpdateProcessing = true;
            TripService.handleAfterUpdate(newTrips, oldTripMap);
        } finally {
            isAfterUpdateProcessing = false;
        }
    }
}