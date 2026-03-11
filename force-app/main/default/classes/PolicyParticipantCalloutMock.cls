@isTest
global class PolicyParticipantCalloutMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(200);

        res.setBody('{ "Clients": [ { "Id": "1233334", "ClientId": "ACC001", "ClientName": "Test Client", "ParentId": "PTX001" } ] }');

        return res;
    }

}