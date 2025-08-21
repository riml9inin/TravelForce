@IsTest
private class MockTest {
    @IsTest
    static void positiveTest() {
        Test.setMock(HttpCalloutMock.class, new Mock().setStatusCode(201).setBody('body'));

        HttpRequest request = new HttpRequest();
        request.setMethod('POST');
        request.setEndpoint('https//:endpoint');
        Http http = new Http();
        HttpResponse response = http.send(request);

        Assert.isTrue(response.getStatusCode() != null);
    }
}