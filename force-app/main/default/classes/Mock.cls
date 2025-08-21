public with sharing class Mock implements HttpCalloutMock {

    HttpResponse response = new HttpResponse();

    public Mock setStatusCode(Integer statusCode) {
        this.response.setStatusCode(statusCode);
        return this;
    }
    public Mock setBody(String body) {
        this.response.setBody(body);
        return this;
    }

    public HttpResponse respond(HttpRequest request) {
        return response;
    }
}