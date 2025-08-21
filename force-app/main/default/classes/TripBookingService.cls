public with sharing class TripBookingService extends TripHelper {

    public static void reassignFlight(List<Trip__c> newTrips, Map<Id, Trip__c> oldTripMap) {
        List<Ticket__c> ticketsToUpdate = new List<Ticket__c>();
        List<Trip__c> tripsToUpdate = new List<Trip__c>();

        Map<Id, Set<Id>> flightContactsMap = new Map<Id, Set<Id>>();

        Set<Id> oldFlightIds = new Set<Id>();
        Set<Id> flightIds = new Set<Id>();

        for (Trip__c newTrip : newTrips) {
            Trip__c oldTrip = oldTripMap.get(newTrip.Id);

            if (!flightContactsMap.containsKey(oldTrip.Flight__c)) {
                flightContactsMap.put(oldTrip.Flight__c, new Set<Id>());
            }

            flightContactsMap.get(oldTrip.Flight__c).add(oldTrip.Contact__c);

            oldFlightIds.add(oldTrip.Flight__c);
            flightIds.add(newTrip.Flight__c);
        }

        Database.update(cancelBookedTickets(oldFlightIds, flightContactsMap));

        Map<Id, List<Ticket__c>> availableTicketsByFlightIdMap = mappingTicketsByFlight(flightIds);

        for (Trip__c newTrip : newTrips) {
            if (availableTicketsByFlightIdMap.containsKey(newTrip.Flight__c) && String.isNotBlank(newTrip.Contact__c) &&
                    !availableTicketsByFlightIdMap.get(newTrip.Flight__c).isEmpty()) {
                Ticket__c firstFreeTicket = availableTicketsByFlightIdMap.get(newTrip.Flight__c).remove(0);

                firstFreeTicket.Contact__c = newTrip.Contact__c;
                ticketsToUpdate.add(firstFreeTicket);

                tripsToUpdate.add(new Trip__c(
                        Id = newTrip.Id, Status__c = TripStatus.FLIGHT_BOOKED)
                );
            } else if (String.isBlank(newTrip.Contact__c)) {
                tripsToUpdate.add(new Trip__c(
                        Id = newTrip.Id, Status__c = TripStatus.STATUS_NULL)
                );
            } else {
                tripsToUpdate.add(new Trip__c(
                        Id = newTrip.Id, Status__c = TripStatus.FLIGHT_SEARCH)
                );
            }
        }

        if (!ticketsToUpdate.isEmpty()) {
            update ticketsToUpdate;
        }
        if (!tripsToUpdate.isEmpty()) {
            update tripsToUpdate;
        }
    }

    private static List<Ticket__c> cancelBookedTickets(Set<Id> oldFlightIds, Map<Id, Set<Id>> flightContactsMap) {
        List<Ticket__c> tickets = new List<Ticket__c>();

        for (Ticket__c ticket : getBookedTicketsByFlightIds(oldFlightIds)) {
            if (flightContactsMap.containsKey(ticket.Flight__c) &&
                    flightContactsMap.get(ticket.Flight__c).contains(ticket.Contact__c)) {
                ticket.Contact__c = null;
                tickets.add(ticket);
            }
        }
        return tickets;
    }
    private static Map<Id, List<Ticket__c>> mappingTicketsByFlight(Set<Id> flightIds) {
        Map<Id, List<Ticket__c>> availableTicketsByFlightIdMap = new Map<Id, List<Ticket__c>>();

        for (Ticket__c ticket : getAvailableTicketsByFlightIds(flightIds)) {
            if (!availableTicketsByFlightIdMap.containsKey(ticket.Flight__c)) {
                availableTicketsByFlightIdMap.put(ticket.Flight__c, new List<Ticket__c>());
            }

            availableTicketsByFlightIdMap.get(ticket.Flight__c).add(ticket);
        }
        return availableTicketsByFlightIdMap;
    }

    private static List<Ticket__c> getAvailableTicketsByFlightIds(Set<Id> flightIds) {
        return [
                SELECT Id, Flight__c, Contact__c
                FROM Ticket__c
                WHERE Flight__c = :flightIds AND Contact__c = NULL
                    ORDER BY CreatedDate ASC, Id ASC
        ];
    }

    private static List<Ticket__c> getBookedTicketsByFlightIds(Set<Id> oldFlightIds) {
        return [
                SELECT Id, Flight__c, Contact__c
                FROM Ticket__c
                WHERE Flight__c = :oldFlightIds AND Contact__c != NULL
        ];
    }
}