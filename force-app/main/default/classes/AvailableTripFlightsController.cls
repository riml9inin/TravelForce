public with sharing class AvailableTripFlightsController {
    @AuraEnabled(Cacheable=false)
    public static List<Flight__c> getAvailableFlights(Date desiredStartDate) {
        System.debug(desiredStartDate);
        return [
                SELECT Id, Name, Start__c
                FROM Flight__c
                WHERE DAY_ONLY(Start__c) = :desiredStartDate
                    AND Id IN (
                        SELECT Flight__c FROM Ticket__c
                        WHERE Contact__c = NULL
                )
                ORDER BY Start__c ASC
        ];
    }
}