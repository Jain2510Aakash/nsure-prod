@isTest
global class PolicyParticipantCalloutMock_Error implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(500); // Force the `else` block
        res.setBody('{ "error": "Internal Server Error" }');
        return res;
    }
}