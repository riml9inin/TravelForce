trigger TripTrigger on Trip__c (before insert, before update, after update) {
    new TripHandler().run();
}